package pzprof;

import java.io.PrintWriter;
import java.io.StringWriter;
import java.lang.instrument.Instrumentation;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.IdentityHashMap;
import java.util.Map;

import se.krka.kahlua.vm.Coroutine;
import se.krka.kahlua.vm.KahluaTable;
import se.krka.kahlua.vm.KahluaThread;
import se.krka.kahlua.vm.LuaCallFrame;
import se.krka.kahlua.vm.LuaClosure;
import se.krka.kahlua.vm.Prototype;

/**
 * A sampling profiler for Project Zomboid's Lua, attached to the running game as a Java agent.
 *
 * A background thread looks at the game's main thread every couple of milliseconds: its Java stack
 * (is it idle, in the engine, or in Lua, and what entered Lua) and the Lua call stack of the game's
 * Kahlua interpreter (which Lua function of which file is running). Nothing in the game is wrapped
 * or changed; the reads are unsynchronised, so a rare sample is garbage, which the totals absorb.
 *
 * Frames are told apart by UIManager.uiRenderTimeMS (it changes once a frame). Every sample is
 * tallied for the whole run and again for the frames that ran long, which is what names a stutter.
 *
 * Arguments (comma separated): out=<file>, seconds=<n>, sleep=<ms>, slow=<ms>, bad=<ms>, stop.
 */
public final class Sampler implements Runnable {
    private static volatile Sampler current;

    /** Test hooks: a Lua thread and a frame counter to use instead of the game's statics. */
    static volatile KahluaThread testThread;
    static volatile long testFrame;
    static volatile boolean testMode;

    private volatile boolean stop;
    private Thread worker;

    private final String out;
    private final long seconds;
    private final long sleepMs;
    private final double slowMs;
    private final double badMs;

    private Thread mainT;
    private Thread renderT;

    private final HashMap<String, double[]> totals = new HashMap<>();
    private final HashMap<String, double[]> frame = new HashMap<>();
    private final IdentityHashMap<Prototype, String> funcIds = new IdentityHashMap<>();
    private final IdentityHashMap<Prototype, Boolean> wrappers = new IdentityHashMap<>();
    private final ArrayList<String> slowFrames = new ArrayList<>();
    private final HashSet<String> filesSeen = new HashSet<>();

    private static final double[] BUCKETS = {14, 19, 25, 33, 50, 100, 250, 2000};
    private final long[] bucketCount = new long[BUCKETS.length + 1];
    private final double[] bucketMs = new double[BUCKETS.length + 1];

    private long frameMark = Long.MIN_VALUE;
    private long frameTicks;
    private double frameMs;
    private long frames;
    private long tickingFrames;
    private long exactFrames;
    private final HashSet<String> ownersSeen = new HashSet<>();
    private long samples;
    private double maxDt;
    private double totalMs;
    private long startNanos;
    private boolean odd;

    private Sampler(Map<String, String> a) {
        out = a.getOrDefault("out", "luasample.tsv");
        seconds = Long.parseLong(a.getOrDefault("seconds", "120"));
        sleepMs = Long.parseLong(a.getOrDefault("sleep", "2"));
        slowMs = Double.parseDouble(a.getOrDefault("slow", "25"));
        badMs = Double.parseDouble(a.getOrDefault("bad", "45"));
    }

    public static void agentmain(String args, Instrumentation inst) {
        start(args);
    }

    public static void premain(String args, Instrumentation inst) {
        start(args);
    }

    static synchronized void start(String args) {
        HashMap<String, String> a = new HashMap<>();
        if (args != null) {
            // jcmd cuts a positional argument at its first '=', so the script writes key*value.
            for (String part : args.split(",")) {
                int eq = part.indexOf('*');
                if (eq < 0) {
                    eq = part.indexOf('=');
                }
                if (eq > 0) {
                    a.put(part.substring(0, eq).trim(), part.substring(eq + 1).trim());
                } else if (!part.trim().isEmpty()) {
                    a.put(part.trim(), "1");
                }
            }
        }
        Sampler old = current;
        if (old != null) {
            old.stop = true;
            try {
                old.worker.join(10000);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
            current = null;
        }
        if (a.containsKey("stop")) {
            return;
        }
        Sampler s = new Sampler(a);
        Thread t = new Thread(s, "Sampler");
        t.setDaemon(true);
        t.setPriority(Thread.MAX_PRIORITY);
        s.worker = t;
        current = s;
        t.start();
    }

    static void joinCurrent() throws InterruptedException {
        Sampler s = current;
        if (s != null) {
            s.worker.join();
        }
    }

    @Override
    public void run() {
        long wallStart = System.currentTimeMillis();
        startNanos = System.nanoTime();
        long last = startNanos;
        long deadline = startNanos + seconds * 1_000_000_000L;
        String error = null;
        try {
            while (!stop) {
                try {
                    Thread.sleep(sleepMs);
                } catch (InterruptedException e) {
                    break;
                }
                long now = System.nanoTime();
                if (now >= deadline) {
                    break;
                }
                double dt = (now - last) / 1e6;
                last = now;
                sampleOnce(now, dt);
            }
        } catch (Throwable t) {
            StringWriter sw = new StringWriter();
            t.printStackTrace(new PrintWriter(sw));
            error = sw.toString();
        }
        try {
            closeFrame(System.nanoTime(), Long.MIN_VALUE);
            write(wallStart, error);
        } catch (Throwable t) {
            t.printStackTrace();
        }
    }

    // ------------------------------------------------------------------ one sample

    private void sampleOnce(long now, double dt) {
        if (mainT == null || !mainT.isAlive()) {
            mainT = find("MainThread");
            renderT = find("main");
            if (mainT == null) {
                add(totals, "A|S|no main thread", dt);
                return;
            }
        }
        StackTraceElement[] st = mainT.getStackTrace();

        long mark = readFrameMark();
        if (mark != frameMark) {
            closeFrame(now, mark);
            frameMark = mark;
            frameTicks = readTicks();
        }
        samples++;
        totalMs += dt;
        frameMs += dt;
        if (dt > maxDt) {
            maxDt = dt;
        }
        if (st.length == 0) {
            add(frame, "S|no stack", dt);
            return;
        }

        int kIn = -1;
        int kOut = -1;
        ownersSeen.clear();
        for (int i = 0; i < st.length; i++) {
            String c = st[i].getClassName();
            if (c.startsWith("se.krka.kahlua")) {
                if (kIn < 0) {
                    kIn = i;
                }
                kOut = i;
            } else {
                // Java that belongs to neither the game nor the JDK: a mod's own, counted once a sample.
                String owner = owner(c);
                if (owner != null && ownersSeen.add(owner)) {
                    add(frame, "J|" + owner, dt);
                }
            }
        }
        if (kIn < 0) {
            engineSample(st, dt);
        } else {
            luaSample(st, kIn, kOut, dt);
        }

        odd = !odd;
        if (odd && renderT != null) {
            StackTraceElement[] rs = renderT.getStackTrace();
            if (rs.length > 0) {
                add(frame, "R|" + firstGame(rs, 0, rs.length) + " <- " + shortName(rs[0]), dt * 2);
            }
        }
    }

    private void engineSample(StackTraceElement[] st, double dt) {
        String state = "engine";
        for (int i = 0; i < st.length && i < 4; i++) {
            String c = st[i].getClassName();
            String m = st[i].getMethodName();
            if (c.equals("java.lang.Thread") && (m.startsWith("yield") || m.startsWith("sleep") || m.equals("onSpinWait"))) {
                state = "idle";
                break;
            }
            if ((c.equals("java.lang.Object") && m.startsWith("wait")) || m.startsWith("park")) {
                state = "wait";
                break;
            }
        }
        add(frame, "S|" + state, dt);
        String game = firstGame(st, 0, st.length);
        if (state.equals("idle")) {
            add(frame, "I|" + game, dt);
            return;
        }
        if (state.equals("wait")) {
            add(frame, "W|" + game, dt);
            return;
        }
        String leaf = shortName(st[0]);
        add(frame, "E|" + (leaf.equals(game) ? game : game + " <- " + leaf), dt);
        add(frame, "P|" + phase(st), dt);
    }

    private void luaSample(StackTraceElement[] st, int kIn, int kOut, double dt) {
        // What entered Lua: the first game frame under the outermost interpreter frame.
        boolean event = false;
        String entry = "?";
        String entryClass = "";
        for (int i = kOut + 1; i < st.length; i++) {
            String c = st[i].getClassName();
            if (c.startsWith("zombie.Lua.LuaEventManager") || c.startsWith("zombie.Lua.Event")) {
                event = true;
                continue;
            }
            if (c.startsWith("java.") || c.startsWith("jdk.") || c.startsWith("se.krka.kahlua")
                    || c.startsWith("zombie.Lua.")) {
                continue;
            }
            entry = shortName(st[i]);
            entryClass = c;
            break;
        }
        String cat = event ? "event" : entryClass.startsWith("zombie.ui.") ? "ui" : "other";
        add(frame, "S|lua-" + cat, dt);
        add(frame, "LE|" + cat + "|" + entry, dt);

        // The Java method Lua is calling right now, if it is inside one.
        String javaLeaf = null;
        for (int i = kIn - 1; i >= 0; i--) {
            String c = st[i].getClassName();
            if (c.startsWith("zombie.") || c.startsWith("fmod") || c.startsWith("org.lwjgl")) {
                javaLeaf = shortName(st[i]);
                break;
            }
        }

        // The Lua call stack itself.
        Prototype bottom = null;
        Prototype top = null;
        String type = "";
        filesSeen.clear();
        try {
            KahluaThread kt = pickThread();
            Coroutine co = kt == null ? null : kt.currentCoroutine;
            if (co != null) {
                LuaCallFrame[] fs = co.getCallframeStack();
                int n = Math.min(co.getCallframeTop(), fs.length);
                for (int i = 0; i < n; i++) {
                    LuaCallFrame f = fs[i];
                    LuaClosure cl = f == null ? null : f.closure;
                    Prototype p = cl == null ? null : cl.prototype;
                    if (p == null) {
                        continue;
                    }
                    top = p;
                    if (isWrapper(p)) {
                        continue;
                    }
                    if (bottom == null) {
                        bottom = p;
                        if (cat.equals("ui")) {
                            type = selfType(co, f);
                        }
                    }
                    String file = p.filename != null ? p.filename : String.valueOf(p.file);
                    if (filesSeen.add(file)) {
                        add(frame, "LF|" + file, dt);
                    }
                }
            }
        } catch (Throwable t) {
            add(frame, "X|lua stack read failed: " + t.getClass().getSimpleName(), dt);
        }
        if (top == null) {
            add(frame, "LS|(unknown)", dt);
            return;
        }
        String topId = funcId(top);
        add(frame, "LS|" + topId, dt);
        if (javaLeaf != null) {
            add(frame, "LJ|" + topId + "|" + javaLeaf, dt);
        }
        add(frame, "LR|" + cat + "|" + funcId(bottom == null ? top : bottom) + "|" + type, dt);
    }

    private static String selfType(Coroutine co, LuaCallFrame f) {
        try {
            Object[] stack = co.objectStack;
            int at = f.localBase;
            if (stack == null || at < 0 || at >= stack.length) {
                return "";
            }
            Object self = stack[at];
            if (self instanceof KahluaTable) {
                Object t = ((KahluaTable) self).rawget("Type");
                if (t instanceof String) {
                    return (String) t;
                }
            }
        } catch (Throwable ignored) {
            // a racy read; the sample just goes without a type
        }
        return "";
    }

    // ------------------------------------------------------------------ helpers

    private static KahluaThread pickThread() {
        KahluaThread t = testThread;
        if (t != null) {
            return t;
        }
        KahluaThread ui = zombie.ui.UIManager.defaultthread;
        KahluaThread lua = zombie.Lua.LuaManager.thread;
        if (ui != null && ui != lua) {
            Coroutine co = ui.currentCoroutine;
            if (co != null && co.getCallframeTop() > 0) {
                return ui;
            }
        }
        return lua != null ? lua : ui;
    }

    private static long readFrameMark() {
        if (testMode) {
            return testFrame;
        }
        try {
            return zombie.ui.UIManager.uiRenderTimeMS;
        } catch (Throwable t) {
            return 0;
        }
    }

    private static long readTicks() {
        if (testMode) {
            return testFrame;
        }
        try {
            zombie.gameStates.IngameState s = zombie.gameStates.IngameState.instance;
            return s == null ? -1 : s.numberTicks;
        } catch (Throwable t) {
            return -1;
        }
    }

    private String funcId(Prototype p) {
        String id = funcIds.get(p);
        if (id == null) {
            int line = p.lines != null && p.lines.length > 0 ? p.lines[0] : 0;
            id = (p.filename != null ? p.filename : String.valueOf(p.file)) + "|" + p.name + "|" + line;
            funcIds.put(p, id);
        }
        return id;
    }

    /** The profiler mod wraps every event handler; its own frames are not the thing being timed. */
    private boolean isWrapper(Prototype p) {
        Boolean w = wrappers.get(p);
        if (w == null) {
            String f = (p.filename != null ? p.filename : String.valueOf(p.file)).toLowerCase();
            w = f.contains("performanceprofiler");
            wrappers.put(p, w);
        }
        return w;
    }

    private static String shortName(StackTraceElement e) {
        String c = e.getClassName();
        int dot = c.lastIndexOf('.');
        String simple = (dot >= 0 ? c.substring(dot + 1) : c) + "." + e.getMethodName();
        String owner = owner(c);
        return owner == null ? simple : owner + ":" + simple;
    }

    /** The top package of a class that is not the game's, the JDK's or a library the game ships; else null. */
    private static String owner(String c) {
        if (c.startsWith("zombie.") || c.startsWith("java.") || c.startsWith("jdk.") || c.startsWith("sun.")
                || c.startsWith("javax.") || c.startsWith("com.sun.") || c.startsWith("se.krka.")
                || c.startsWith("org.lwjgl") || c.startsWith("fmod.") || c.startsWith("org.joml")
                || c.startsWith("gnu.trove") || c.startsWith("pzprof.") || c.startsWith("org.lwjglx")
                || c.startsWith("imgui.") || c.startsWith("astar.") || c.startsWith("com.google.")
                || c.startsWith("org.apache.") || c.startsWith("de.jarnbjo.") || c.startsWith("N3D.")) {
            return null;
        }
        int a = c.indexOf('.');
        if (a < 0) {
            return "(default package)";
        }
        String first = c.substring(0, a);
        if (first.equals("com") || first.equals("org") || first.equals("net") || first.equals("me")
                || first.equals("io")) {
            int b = c.indexOf('.', a + 1);
            return b < 0 ? c : c.substring(0, b);
        }
        return first;
    }

    /** The innermost frame that belongs to the game (or a mod's Java), from index a to b. */
    private static String firstGame(StackTraceElement[] st, int a, int b) {
        for (int i = a; i < b; i++) {
            String c = st[i].getClassName();
            if (!c.startsWith("java.") && !c.startsWith("jdk.") && !c.startsWith("sun.")
                    && !c.startsWith("org.lwjgl") && !c.startsWith("se.krka.kahlua")) {
                return shortName(st[i]);
            }
        }
        return shortName(st[a]);
    }

    /** The outer call chain: up to six game frames, outermost first. */
    private static String phase(StackTraceElement[] st) {
        StringBuilder sb = new StringBuilder();
        int n = 0;
        for (int i = st.length - 1; i >= 0 && n < 6; i--) {
            String c = st[i].getClassName();
            if (c.startsWith("java.") || c.startsWith("jdk.") || c.startsWith("sun.")) {
                continue;
            }
            if (n > 0) {
                sb.append(" > ");
            }
            sb.append(shortName(st[i]));
            n++;
        }
        return sb.toString();
    }

    private static Thread find(String name) {
        for (Thread t : Thread.getAllStackTraces().keySet()) {
            if (name.equals(t.getName())) {
                return t;
            }
        }
        return null;
    }

    private static void add(HashMap<String, double[]> m, String key, double v) {
        double[] slot = m.get(key);
        if (slot == null) {
            slot = new double[1];
            m.put(key, slot);
        }
        slot[0] += v;
    }

    // ------------------------------------------------------------------ frames

    private void closeFrame(long now, long nextMark) {
        if (frame.isEmpty()) {
            frameMs = 0;
            return;
        }
        // The marker is the wall-clock millisecond of the frame's UI render, so the gap between two
        // of them is the frame's real length; the samples in it only add up to within one sample.
        double dur = frameMs;
        if (!testMode && frameMark != Long.MIN_VALUE && nextMark != Long.MIN_VALUE) {
            long gap = nextMark - frameMark;
            if (gap > 0 && gap < 60000) {
                dur = gap;
                exactFrames++;
            }
        }
        boolean ticking = readTicks() != frameTicks;
        frames++;
        if (ticking) {
            tickingFrames++;
        }
        int b = 0;
        while (b < BUCKETS.length && dur >= BUCKETS[b]) {
            b++;
        }
        bucketCount[b]++;
        bucketMs[b] += dur;

        String scope = dur >= 2000 ? "STALL|" : "A|";
        for (Map.Entry<String, double[]> e : frame.entrySet()) {
            double v = e.getValue()[0];
            add(totals, scope + e.getKey(), v);
            if (!ticking && e.getKey().startsWith("S|")) {
                add(totals, "NT|" + e.getKey(), v);
            }
            if (dur >= slowMs && dur < 2000) {
                add(totals, "SLOW|" + e.getKey(), v);
                if (dur >= badMs) {
                    add(totals, "BAD|" + e.getKey(), v);
                }
            }
        }
        if (dur >= slowMs && slowFrames.size() < 2000) {
            slowFrames.add(describe(now, dur, ticking));
        }
        frame.clear();
        frameMs = 0;
    }

    private String describe(long now, double dur, boolean ticking) {
        StringBuilder states = new StringBuilder();
        ArrayList<Map.Entry<String, double[]>> detail = new ArrayList<>();
        for (Map.Entry<String, double[]> e : frame.entrySet()) {
            String k = e.getKey();
            if (k.startsWith("S|")) {
                states.append(k, 2, k.length()).append('=').append(Math.round(e.getValue()[0])).append(' ');
            } else if (k.startsWith("LR|") || k.startsWith("E|") || k.startsWith("W|") || k.startsWith("LS|")) {
                detail.add(e);
            }
        }
        detail.sort((x, y) -> Double.compare(y.getValue()[0], x.getValue()[0]));
        StringBuilder sb = new StringBuilder();
        sb.append(String.format(java.util.Locale.ROOT, "%.1f", (now - startNanos) / 1e9)).append('\t');
        sb.append(String.format(java.util.Locale.ROOT, "%.1f", dur)).append('\t').append(ticking ? 1 : 0).append('\t');
        sb.append(states.toString().trim());
        for (int i = 0; i < detail.size() && i < 5; i++) {
            sb.append('\t').append(Math.round(detail.get(i).getValue()[0])).append(' ').append(detail.get(i).getKey());
        }
        return sb.toString();
    }

    // ------------------------------------------------------------------ output

    private void write(long wallStart, String error) throws Exception {
        StringBuilder sb = new StringBuilder(1 << 16);
        sb.append("#wallStart\t").append(wallStart).append('\n');
        sb.append("#seconds\t").append(String.format(java.util.Locale.ROOT, "%.1f", totalMs / 1000.0)).append('\n');
        sb.append("#samples\t").append(samples).append('\n');
        sb.append("#maxSampleGapMs\t").append(String.format(java.util.Locale.ROOT, "%.1f", maxDt)).append('\n');
        sb.append("#frames\t").append(frames).append('\n');
        sb.append("#tickingFrames\t").append(tickingFrames).append('\n');
        sb.append("#exactFrames\t").append(exactFrames).append('\n');
        sb.append("#slowMs\t").append(slowMs).append('\n');
        sb.append("#badMs\t").append(badMs).append('\n');
        if (error != null) {
            sb.append("#error\t").append(error.replace('\n', ' ').replace('\r', ' ')).append('\n');
        }
        for (int i = 0; i < bucketCount.length; i++) {
            String label = i == 0 ? "<" + (int) BUCKETS[0]
                    : i == BUCKETS.length ? ">=" + (int) BUCKETS[i - 1]
                    : (int) BUCKETS[i - 1] + "-" + (int) BUCKETS[i];
            sb.append("H\t").append(label).append('\t').append(bucketCount[i]).append('\t')
                    .append(String.format(java.util.Locale.ROOT, "%.1f", bucketMs[i])).append('\n');
        }
        for (String f : slowFrames) {
            sb.append("F\t").append(f).append('\n');
        }
        for (Map.Entry<String, double[]> e : totals.entrySet()) {
            sb.append("K\t").append(e.getKey().replace('\t', ' ').replace('\n', ' ')).append('\t')
                    .append(String.format(java.util.Locale.ROOT, "%.2f", e.getValue()[0])).append('\n');
        }
        // Written whole and then renamed, so whoever waits for the file never reads half of it.
        java.nio.file.Path tmp = Paths.get(out + ".tmp");
        Files.write(tmp, sb.toString().getBytes(StandardCharsets.UTF_8));
        Files.move(tmp, Paths.get(out), java.nio.file.StandardCopyOption.REPLACE_EXISTING);
    }
}

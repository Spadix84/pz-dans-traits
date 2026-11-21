package pzprof;

import se.krka.kahlua.j2se.J2SEPlatform;
import se.krka.kahlua.luaj.compiler.LuaCompiler;
import se.krka.kahlua.vm.KahluaTable;
import se.krka.kahlua.vm.KahluaThread;
import se.krka.kahlua.vm.LuaClosure;

/**
 * Runs the sampler against a Lua loop outside the game, to prove it reads the Lua stack.
 * Usage: java -cp <agent jar>;<projectzomboid.jar> pzprof.SelfTest <out file>
 */
public final class SelfTest {
    private static final String LUA = String.join("\n",
            "local function leaf(n)",
            "  local s = 0",
            "  for i = 1, n do s = s + i % 7 end",
            "  return s",
            "end",
            "local function heavy() return leaf(400000) end",
            "local function light() return leaf(100000) end",
            "function frameWork()",
            "  heavy()",
            "  light()",
            "end");

    public static void main(String[] args) throws Exception {
        String out = args.length > 0 ? args[0] : "selftest.tsv";
        J2SEPlatform platform = new J2SEPlatform();
        KahluaTable env = platform.newEnvironment();
        KahluaThread kt = new KahluaThread(platform, env);
        LuaClosure chunk = LuaCompiler.loadstring(LUA, "C:/fake/steamapps/workshop/content/108600/123/mods/TestMod/42/media/lua/client/SelfTest.lua", env);
        kt.call(chunk, null, null, null);
        Object work = env.rawget("frameWork");

        Sampler.testThread = kt;
        Sampler.testMode = true;
        Thread main = new Thread(() -> {
            long end = System.currentTimeMillis() + 6000;
            long n = 0;
            while (System.currentTimeMillis() < end) {
                Sampler.testFrame = ++n;
                kt.call(work, null, null, null);
                // every tenth "frame" runs three times as long
                if (n % 10 == 0) {
                    kt.call(work, null, null, null);
                    kt.call(work, null, null, null);
                }
                Thread.yield();
            }
        }, "MainThread");
        main.start();
        Sampler.start("out*" + out + ",seconds*4");
        Sampler.joinCurrent();
        main.join();
        System.out.println("wrote " + out);
    }
}

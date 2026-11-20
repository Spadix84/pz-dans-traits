-- First Aid practice on a corpse: stitching, or a dissection
-- (DanTraits_FirstAid.lua). Crouched over the body like looting it; done when
-- complete() runs DanTraits_PracticeDone, which uses the tools, marks the body
-- and takes the cost, and says what the practice was worth in experience.
require "TimedActions/ISBaseTimedAction"

ISVitalityPracticeAction = ISBaseTimedAction:derive("ISVitalityPracticeAction")

function ISVitalityPracticeAction:isValid()
    if not DanTraits_PracticeCan then return false end
    local there = false
    pcall(function() there = self.corpse:getSquare() ~= nil and self.corpse:getStaticMovingObjectIndex() >= 0 end)
    return there and DanTraits_PracticeCan(self.character, self.corpse, self.kind) == true
end

function ISVitalityPracticeAction:waitToStart()
    self.character:faceThisObject(self.corpse)
    return self.character:shouldBeTurning()
end

function ISVitalityPracticeAction:update()
    self.character:faceThisObject(self.corpse)
    self.character:setMetabolicTarget(Metabolics.LightDomestic)
end

function ISVitalityPracticeAction:start()
    self:setActionAnim("Loot")
    self.character:SetVariable("LootPosition", "Low")
    self:setOverrideHandModels(nil, nil)
    self.character:reportEvent("EventLootItem")
end

function ISVitalityPracticeAction:complete()
    local xp = DanTraits_PracticeDone and DanTraits_PracticeDone(self.character, self.corpse, self.kind) or 0
    if xp > 0 then pcall(function() addXp(self.character, Perks.Doctor, xp) end) end
    return true
end

function ISVitalityPracticeAction:getDuration()
    if self.character:isTimedActionInstant() then return 1 end
    local base = (DanTraits_FirstAidConst and DanTraits_FirstAidConst[self.kind == "dissect" and "DISSECT" or "STITCH"].time) or 900
    return base
end

function ISVitalityPracticeAction:new(character, corpse, kind)
    local o = ISBaseTimedAction.new(self, character)
    o.character = character
    o.corpse = corpse
    o.kind = kind
    o.stopOnWalk = true
    o.stopOnRun = true
    o.stopOnAim = true
    o.maxTime = o:getDuration()
    return o
end

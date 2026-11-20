-- A sitting with the Pharmacist's Handbook (DanTraits_FirstAid.lua): read like
-- a book, done when complete() runs DanTraits_StudyDone, which takes the cost,
-- teaches the next combination of medicines and says what the sitting was
-- worth in First Aid experience.
require "TimedActions/ISBaseTimedAction"

ISVitalityStudyAction = ISBaseTimedAction:derive("ISVitalityStudyAction")

function ISVitalityStudyAction:isValid()
    if not DanTraits_StudyCan or DanTraits_StudyCan(self.character) ~= true then return false end
    return self.character:getInventory():contains(self.item)
end

function ISVitalityStudyAction:update()
    self.item:setJobDelta(self:getJobDelta())
    self.character:setMetabolicTarget(Metabolics.SeatedResting)
end

function ISVitalityStudyAction:start()
    self.item:setJobType(getText("ContextMenu_DanTraits_Study"))
    self.item:setJobDelta(0.0)
    self:setActionAnim(CharacterActionAnims.Read)
    self:setOverrideHandModels(nil, self.item)
    self.character:setReading(true)
    self.character:reportEvent("EventRead")
end

function ISVitalityStudyAction:stop()
    self.item:setJobDelta(0.0)
    self.character:setReading(false)
    ISBaseTimedAction.stop(self)
end

function ISVitalityStudyAction:perform()
    self.item:setJobDelta(0.0)
    self.character:setReading(false)
    ISBaseTimedAction.perform(self)
end

function ISVitalityStudyAction:complete()
    local xp = DanTraits_StudyDone and DanTraits_StudyDone(self.character) or 0
    if xp > 0 then pcall(function() addXp(self.character, Perks.Doctor, xp) end) end
    return true
end

function ISVitalityStudyAction:getDuration()
    if self.character:isTimedActionInstant() then return 1 end
    return (DanTraits_FirstAidConst and DanTraits_FirstAidConst.STUDY.time) or 1800
end

function ISVitalityStudyAction:new(character, item)
    local o = ISBaseTimedAction.new(self, character)
    o.character = character
    o.item = item
    o.stopOnWalk = true
    o.stopOnRun = true
    o.stopOnAim = true
    o.maxTime = o:getDuration()
    return o
end

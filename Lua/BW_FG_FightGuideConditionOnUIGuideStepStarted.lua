local BW_FG_FightGuideConditionOnUIGuideStepStarted = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionOnUIGuideStepStarted:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.UIGuideID = nil
  self.StepIDSet = nil
  self.OnUIGuideStartBindID = nil
  self.FastCoreTickHandle = nil
  self.AlreadyTriggered = false
end

function BW_FG_FightGuideConditionOnUIGuideStepStarted:OnUnInit()
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  local GuideModule = self.System and self.System:GetOtherSubModule("Guide") or nil
  if GuideModule and self.OnUIGuideStartBindID then
    GuideModule:UnRegisterGuideStartDelegate(self.OnUIGuideStartBindID)
  end
  self.OnUIGuideStartBindID = nil
  self.StepIDSet = nil
  self.UIGuideID = nil
end

function BW_FG_FightGuideConditionOnUIGuideStepStarted:OnCondition(Args)
  self.AlreadyTriggered = false
  self.UIGuideID = nil
  self.StepIDSet = {}
  if Args and nil ~= Args[1] then
    self.UIGuideID = math.tointeger(Args[1])
  end
  if Args then
    for index = 2, 4 do
      local step_id = nil ~= Args[index] and math.tointeger(Args[index]) or nil
      if step_id and 0 ~= step_id then
        self.StepIDSet[step_id] = true
      end
    end
  end
  local GuideModule = self.System and self.System:GetOtherSubModule("Guide") or nil
  if GuideModule and not self.OnUIGuideStartBindID then
    self.OnUIGuideStartBindID = GuideModule:RegisterGuideStartDelegate(self, self.OnUIGuideStepStart)
  end
  if not self.FastCoreTickHandle then
    self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  end
end

function BW_FG_FightGuideConditionOnUIGuideStepStarted:OnUIGuideStepStart(guide_step_id, sub_guide_cfg, step_type, guide_group_id)
  if self.AlreadyTriggered then
    return
  end
  if self.UIGuideID ~= guide_group_id then
    return
  end
  if not self.StepIDSet or not self.StepIDSet[guide_step_id] then
    return
  end
  self.AlreadyTriggered = true
  self:Trigger()
end

function BW_FG_FightGuideConditionOnUIGuideStepStarted:OnFastCoreTick()
  if self.AlreadyTriggered then
    return
  end
  local GuideModule = self.System and self.System:GetOtherSubModule("Guide") or nil
  if not (GuideModule and self.UIGuideID and self.StepIDSet) or next(self.StepIDSet) == nil then
    _SP.Logger.LogError("BW_FG_FightGuideConditionOnUIGuideStepStarted:OnFastCoreTick - invalid guide step config, guide_id=%s", tostring(self.UIGuideID))
    self.AlreadyTriggered = true
    self:Trigger()
    return
  end
  for step_id, _ in pairs(self.StepIDSet) do
    if GuideModule:IsGuideStepStarted(self.UIGuideID, step_id) then
      self.AlreadyTriggered = true
      self:Trigger()
      return
    end
  end
end

return _SP.LuaClass(BW_FG_FightGuideConditionOnUIGuideStepStarted)

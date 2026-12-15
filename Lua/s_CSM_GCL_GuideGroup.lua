local s_CSM_GCL_GuideGroup = {}

function s_CSM_GCL_GuideGroup:OnConstruct(System, GuideGroup, GuideGroupIndex)
  self.System = System
  self.GuideItems = GuideGroup
  self.GroupIndex = GuideGroupIndex
  self.CurrentGuideItems = {}
  self.OnTriggerDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.OnGroupFinishedDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.Finished = false
  self.bProcessing = false
end

function s_CSM_GCL_GuideGroup:RegisterItemTriggerDelegate(LuaObject, Callback, ...)
  self.OnTriggerDelegate:Bind(LuaObject, Callback, ...)
end

function s_CSM_GCL_GuideGroup:RegisterGroupFinishedDelegate(LuaObject, Callback, ...)
  self.OnGroupFinishedDelegate:Bind(LuaObject, Callback, ...)
end

function s_CSM_GCL_GuideGroup:OnCoreTick(DeltaTime)
  for _, ConditionItem in pairs(self.CurrentGuideItems) do
    if ConditionItem:IsTriggered() and not ConditionItem:IsFinished() then
      _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System:ResetConditionTrigger")
      ConditionItem:Reset()
    end
  end
end

function s_CSM_GCL_GuideGroup:IsGroupProcessing()
  return self.bProcessing
end

function s_CSM_GCL_GuideGroup:OnConditionTrigger(GuideItemId)
  local ConditionItem = self.CurrentGuideItems[GuideItemId]
  if not ConditionItem then
    _SP.Logger.LogError("s_CSM_GCL_System:OnConditionTrigger - ConditionType is not valid. GuideIndex: %d CID: %d", self.GroupIndex, GuideItemId)
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System:OnConditionTrigger - GuideItemID: %s, LeftTimes: %d, RequireTimes: %d", GuideItemId, ConditionItem.TriggerTimes, ConditionItem.RequireTimes)
  self.OnTriggerDelegate:ExecuteIfBind(GuideItemId, ConditionItem.TriggerTimes, ConditionItem.RequireTimes)
  if ConditionItem and ConditionItem:IsFinished() then
    ConditionItem:UnInit()
    self.CurrentGuideItems[GuideItemId] = nil
    self.System:TrackDataReport_Guide(3, self.GroupIndex, 3, GuideItemId, 2)
  else
  end
  for _, _ in pairs(self.CurrentGuideItems) do
    return
  end
  self.System:TrackDataReport_Guide(3, self.GroupIndex, 2, GuideItemId, 2)
  self.Finished = true
  self.bProcessing = false
  self.OnGroupFinishedDelegate:ExecuteIfBind(self.GroupIndex)
end

function s_CSM_GCL_GuideGroup:ProcessGuideGroup()
  for _, GuideItemCfg in ipairs(self.GuideItems) do
    if not self:StartCondition(GuideItemCfg) then
      return false
    end
  end
  self.bProcessing = true
  return true
end

function s_CSM_GCL_GuideGroup:StartCondition(GuideItemCfg)
  local ConditionCfg = self.System:GetConditionConfig(GuideItemCfg.Condition)
  local ConditionType = ConditionCfg.ConditionType
  local ConditionClassPath = self.System.SubModuleConfig.ConditionMap[ConditionCfg.ConditionType]
  local ConditionParam = ConditionCfg.ConditionParam
  if not ConditionClassPath then
    _SP.Logger.LogError("s_CSM_GCL_System:StartGuide - ConditionType is not valid. GuideIndex: %d, CfgItemID %d, CID: %d", self.GroupIndex, GuideItemCfg.ID, ConditionType)
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System:StartCondition GuideIndex: %d, CfgItemID %d, CID: %d", self.GroupIndex, GuideItemCfg.ID, ConditionType)
  local ConditionClass = require(ConditionClassPath)
  if not ConditionClass then
    _SP.Logger.LogError("s_CSM_GCL_System:StartGuide - ConditionType is not valid. GuideIndex: %d, CfgItemID %d, CID: %d", self.GroupIndex, GuideItemCfg.ID, ConditionType)
    return false
  end
  local ConditionItem = ConditionClass.New(self.System, GuideItemCfg.ID, ConditionType, GuideItemCfg.FinishTimes)
  ConditionItem:RegisterDelegate(self, self.OnConditionTrigger)
  ConditionItem:OnCondition(ConditionParam)
  if GuideItemCfg.MaxDuration then
    ConditionItem:StartExpireTimer(GuideItemCfg.MaxDuration)
  end
  self.CurrentGuideItems[GuideItemCfg.ID] = ConditionItem
  return true
end

function s_CSM_GCL_GuideGroup:UnInit()
  for _, ConditionItem in pairs(self.CurrentGuideItems) do
    ConditionItem:UnInit()
  end
  self.CurrentGuideItems = {}
  self.System = nil
  self.OnTriggerDelegate:UnBind()
  self.OnTriggerDelegate = nil
  self.OnGroupFinishedDelegate:UnBind()
  self.OnGroupFinishedDelegate = nil
  self.Finished = false
end

function s_CSM_GCL_GuideGroup:GM_RandomTrigger()
  _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System:GM_RandomTrigger Random Trigger Once")
  for _, anonymous in pairs(self.CurrentGuideItems) do
    anonymous:Trigger()
    break
  end
end

return _SP.LuaClass(s_CSM_GCL_GuideGroup)

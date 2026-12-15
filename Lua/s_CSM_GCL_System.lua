local s_CSM_GCL_System = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GCL_System:OnConstruct(waitingList)
  self.CheckListGroupConfig = nil
  self.CheckListItemConfig = nil
  self.CheckListConditionConfig = nil
  self.CurrentGuideID = nil
  self.GuideList = {}
  self.CurrentGuideGroupObject = nil
  self.CurrentGuideGroups = {}
  self.CurrentGuideGroupIDS = {}
  self.CurrentGuideGroupID = 0
  self.CurrentGuideItemID = 0
  self.bIsProcessing = false
  self.bStarted = false
  self.GuideItemTriggerMulticastDelegate = nil
  self.GuideGroupTriggerMulticastDelegate = nil
  self.GuideEndMulticastDelegate = nil
  self.GuideStartMulticastDelegate = nil
  self.SubModuleConfig = nil
  self.UIAnimationMaxDuration = 2.0
  self.TimerEvent_UIAnimTimeOut = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_UIAnimTimeOut:Bind(self, self.OnUIAnimationTimeOut)
end

function s_CSM_GCL_System:OnInitialize(waitingList)
  self.GuideStartMulticastDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GuideEndMulticastDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GuideItemTriggerMulticastDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GuideGroupTriggerMulticastDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CheckListGroupConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CheckListGourpGuideTable)
  self.CheckListItemConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CheckListItemGuideTable)
  self.CheckListConditionConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CheckListFightGuideTable)
  self.SubModuleConfig = self.ParentSubModule.SubModuleConfig
end

function s_CSM_GCL_System:OnInitializeNetworkData(waitingList)
end

function s_CSM_GCL_System:OnActive()
end

function s_CSM_GCL_System:OnClear(waitingList)
end

function s_CSM_GCL_System:OnUnInitialize()
  if self.bStarted then
    self:EndGuide()
  end
  self.CheckListGroupConfig = nil
  self.CheckListItemConfig = nil
  self.CheckListConditionConfig = nil
  self.TimerEvent_UIAnimTimeOut:Reset()
end

function s_CSM_GCL_System:OnCoreTick(DeltaTime)
  if not self.CurrentGuideGroupObject then
    return
  end
  if self.TimerEvent_UIAnimTimeOut:IsStart() then
    self.TimerEvent_UIAnimTimeOut:TickEvent(DeltaTime)
  end
  if self.CurrentGuideGroupObject.Finished then
    if not self:ProcessNextGuideGroup() then
      self:NextGuide()
    end
  else
    self.CurrentGuideGroupObject:OnCoreTick(DeltaTime)
  end
end

function s_CSM_GCL_System:RegisterGuideStartDelegate(LuaObj, Callback)
  if self.GuideStartMulticastDelegate then
    return self.GuideStartMulticastDelegate:Register(LuaObj, Callback)
  end
end

function s_CSM_GCL_System:UnRegisterGuideStartDelegate(BindID)
  if self.GuideStartMulticastDelegate then
    self.GuideStartMulticastDelegate:UnRegister(BindID)
  end
end

function s_CSM_GCL_System:RegisterGuideEndDelegate(LuaObj, Callback)
  if self.GuideEndMulticastDelegate then
    return self.GuideEndMulticastDelegate:Register(LuaObj, Callback)
  end
end

function s_CSM_GCL_System:UnRegisterGuideEndDelegate(BindID)
  if self.GuideEndMulticastDelegate then
    self.GuideEndMulticastDelegate:UnRegister(BindID)
  end
end

function s_CSM_GCL_System:RegisterGuideItemTriggerDelegate(LuaObj, Callback)
  if self.GuideItemTriggerMulticastDelegate then
    return self.GuideItemTriggerMulticastDelegate:Register(LuaObj, Callback)
  end
end

function s_CSM_GCL_System:UnRegisterGuideItemTriggerDelegate(BindID)
  if self.GuideItemTriggerMulticastDelegate then
    self.GuideItemTriggerMulticastDelegate:UnRegister(BindID)
  end
end

function s_CSM_GCL_System:RegisterGuideGroupTriggerDelegate(LuaObj, Callback)
  if self.GuideGroupTriggerMulticastDelegate then
    return self.GuideGroupTriggerMulticastDelegate:Register(LuaObj, Callback)
  end
end

function s_CSM_GCL_System:UnRegisterGuideGroupTriggerDelegate(BindID)
  if self.GuideGroupTriggerMulticastDelegate then
    self.GuideGroupTriggerMulticastDelegate:UnRegister(BindID)
  end
end

function s_CSM_GCL_System:StartGuide(GuideID)
  _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System:StartGuide - GuideID: %s", tostring(GuideID))
  if self.CurrentGuideID == GuideID then
    _SP.Logger.LogError("s_CSM_GCL_System:StartGuide - Guide is already started")
    return
  end
  local GroupConfig = self:GetGroupConfig(GuideID)
  if not GroupConfig then
    _SP.Logger.LogError("s_CSM_GCL_System:StartGuide - GuideID is invalid")
    return
  end
  local GuideItems = {}
  for _, value in ipairs(GroupConfig.Items) do
    GuideItems[#GuideItems + 1] = tonumber(value)
  end
  if 0 == #GuideItems then
    _SP.Logger.LogError("s_CSM_GCL_System:StartGuide - GuideItem is nil")
    return
  end
  if self.bStarted then
    self.GuideList[#self.GuideList + 1] = GuideID
    return
  end
  self.CurrentGuideID = GuideID
  self.bStarted = true
  if not self:ProcessGuide(GuideItems) then
    self:EndGuide()
  end
  self:TrackDataReport_Guide(1, 1, 1, 1, 1)
  if self.GuideStartMulticastDelegate then
    self.GuideStartMulticastDelegate:Broadcast(self.CurrentGuideID)
  end
end

function s_CSM_GCL_System:GetItemConfig(ItemID)
  return self.CheckListItemConfig and self.CheckListItemConfig[ItemID] or nil
end

function s_CSM_GCL_System:GetGroupConfig(ItemID)
  return self.CheckListGroupConfig and self.CheckListGroupConfig[ItemID] or nil
end

function s_CSM_GCL_System:GetConditionConfig(ItemID)
  return self.CheckListConditionConfig and self.CheckListConditionConfig[ItemID] or nil
end

function s_CSM_GCL_System:GetGuideGroup(GroupID)
  if not self.CurrentGuideGroups[GroupID] then
    self.CurrentGuideGroups[GroupID] = {}
  end
  return self.CurrentGuideGroups[GroupID]
end

function s_CSM_GCL_System:ProcessGuide(GuideItems)
  _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System:ProcessGuide GuideID: %s", tostring(self.CurrentGuideID))
  self.bIsProcessing = true
  local Groups = {}
  for _, ItemID in ipairs(GuideItems) do
    local GuideItemCfg = self:GetItemConfig(ItemID)
    if GuideItemCfg then
      local GuideGroup = self:GetGuideGroup(GuideItemCfg.GroupID)
      GuideGroup[#GuideGroup + 1] = GuideItemCfg
      Groups[GuideItemCfg.GroupID] = true
    end
  end
  for GroupID, _ in pairs(Groups) do
    self.CurrentGuideGroupIDS[#self.CurrentGuideGroupIDS + 1] = GroupID
  end
  table.sort(self.CurrentGuideGroupIDS, function(a, b)
    return a < b
  end)
  if not self:ProcessNextGuideGroup() then
    self:EndGuide()
    self.bIsProcessing = false
    return false
  end
  self.bIsProcessing = false
  return true
end

function s_CSM_GCL_System:ProcessNextGuideGroup()
  if 0 == #self.CurrentGuideGroupIDS then
    _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System:ProcessNextGuideGroup No Waiting Group")
    return false
  end
  local GuideGroupIndex = self.CurrentGuideGroupIDS[1]
  _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System:ProcessNextGuideGroup GuideID: %s", tostring(GuideGroupIndex))
  local GuideGroup = self:GetGuideGroup(GuideGroupIndex)
  self.CurrentGuideGroupObject = _SP.MakeClass(self.SubModuleConfig.GroupObjPath).New(self, GuideGroup, GuideGroupIndex)
  self.CurrentGuideGroupObject:RegisterItemTriggerDelegate(self, self.OnItemTrigger)
  self.CurrentGuideGroupObject:RegisterGroupFinishedDelegate(self, self.OnGroupTrigger)
  self.TimerEvent_UIAnimTimeOut:Start(false, self.UIAnimationMaxDuration)
  self.CurrentGuideGroupID = GuideGroupIndex
  table.remove(self.CurrentGuideGroupIDS, 1)
  return true
end

function s_CSM_GCL_System:OnUIAnimationTimeOut()
  if self.CurrentGuideGroupObject and self.CurrentGuideGroupObject:IsGroupProcessing() then
    return
  end
  _SP.Logger.LogWarn("s_CSM_GCL_System:OnUIAnimationTimeOut - GuideID: %s, GuideGroupIdx: %s", tostring(self.CurrentGuideID), tostring(self.CurrentGuideGroupID))
  self:OnCurrentListAnimationEnd()
end

function s_CSM_GCL_System:OnCurrentListAnimationEnd(GroupID)
  if not self.CurrentGuideGroupObject then
    _SP.Logger.LogError("s_CSM_GCL_System:OnCurrentListAnimationEnd - CurrentGuideGroupObject is nil")
    return
  end
  if self.CurrentGuideGroupObject:IsGroupProcessing() then
    return
  end
  if not self.CurrentGuideGroupObject:ProcessGuideGroup() then
    self.CurrentGuideGroupObject:UnInit()
    self:EndGuide()
    return false
  end
end

function s_CSM_GCL_System:EndGuide()
  _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System:EndGuide - GuideID: %s", tostring(self.CurrentGuideID))
  if self.CurrentGuideGroupObject then
    self.CurrentGuideGroupObject:UnInit()
  end
  self:TrackDataReport_Guide(2, self.CurrentGuideGroupID, 2, self.CurrentGuideItemID, 2, _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal)
  local GuideID = self.CurrentGuideGroupID
  self.GuideList = {}
  self.CurrentGuideGroupObject = nil
  self.CurrentGuideGroups = {}
  self.CurrentGuideGroupIDS = {}
  self.CurrentGuideGroupID = 0
  self.CurrentGuideID = nil
  self.bIsProcessing = false
  self.bStarted = false
  if self.GuideEndMulticastDelegate then
    self.GuideEndMulticastDelegate:Broadcast(GuideID)
  end
end

function s_CSM_GCL_System:NextGuide()
  if 0 == #self.GuideList then
    self:EndGuide()
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System:NextGuide - GuideID: %s", tostring(self.GuideList[1]))
  self:StartGuide(self.GuideList[1])
  table.remove(self.GuideList, 1)
end

function s_CSM_GCL_System:GetRunningGuideGroup()
  return self.CurrentGuideGroupObject, self.CurrentGuideGroupID
end

function s_CSM_GCL_System:OnItemTrigger(GuideItemID, TriggerTimes, RequireTimes)
  _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System:OnItemFinishTrigger - GuideID: %s, GuideItemID: %s", self.CurrentGuideID, GuideItemID)
  self.CurrentGuideItemID = GuideItemID
  self:TrackDataReport_Guide(3, self.CurrentGuideGroupID, 3, self.CurrentGuideItemID, 1)
  if self.GuideItemTriggerMulticastDelegate then
    self.GuideItemTriggerMulticastDelegate:Broadcast(self.CurrentGuideID, GuideItemID, TriggerTimes, RequireTimes)
  end
end

function s_CSM_GCL_System:OnGroupTrigger(GroupIndex)
  _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System:OnGroupTrigger - GuideID: %d, GroupIndex: %d", self.CurrentGuideID, GroupIndex)
  self:TrackDataReport_Guide(3, GroupIndex, 3, self.CurrentGuideItemID, 1)
  if self.GuideGroupTriggerMulticastDelegate then
    self.GuideGroupTriggerMulticastDelegate:Broadcast(self.CurrentGuideID, GroupIndex)
  end
end

function s_CSM_GCL_System:IsGuideStarted()
  return self.bStarted
end

function s_CSM_GCL_System:IsGuiding(guide_id)
  if type(guide_id) ~= "number" then
    return #self.GuideList > 0
  end
  if self.CurrentGuideID == guide_id then
    return true
  end
  for _, guide_data in pairs(self.GuideList) do
    if guide_data.ID == guide_id then
      return true
    end
  end
  return false
end

function s_CSM_GCL_System:_Gm_RandomTrigger()
  if self.CurrentGuideGroupObject then
    self.CurrentGuideGroupObject:GM_RandomTrigger()
  end
end

function s_CSM_GCL_System:TrackDataReport_Guide(GuideState, GuideStep, GuideStepState, GuideNode, GuideNodeState, EndReason)
  local UserGuideActionID = _SP.TrackSystem:UpdateActionID("User_Guide")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = UserGuideActionID
  event_data.guide_id = self.CurrentGuideID
  event_data.guide_id_type = 5
  event_data.guide_state_type = tostring(GuideState)
  event_data.guide_step = GuideStep
  event_data.guide_state_step_type = tostring(GuideStepState)
  event_data.guide_node = GuideNode
  event_data.guide_status = GuideNodeState
  if 2 == GuideState then
    event_data.end_type = EndReason
  end
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Guide, "None", "None", event_data)
end

return s_CSM_GCL_System

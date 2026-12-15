local s_BW_CUI_UrbanMemorySubmitSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_CUI_UrbanMemorySubmitSystem:OnConstruct(waitingList)
  self.bHideCurrentCharacter = false
  self.TimerEvent_CameraAnimation = _SP.DeclarationUtil:LuaTimerEvent()
end

function s_BW_CUI_UrbanMemorySubmitSystem:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CoreCollectionSubmitUI,
    AudioID = 0,
    WidgetName = "UMG_UrbanMemoryUI_Submit_Main"
  })
  self.UrbanMemoryModule = self:GetOtherSubModule("UrbanMemory")
  if self.UrbanMemoryModule then
    self.BindSubmitAllDataID = self.UrbanMemoryModule:Register_Delegate_RefreshCoreCollectionUI_AllData(self, self.OnOpenUrbanSubmitWidget)
    self.BindSubmitUpdateID = self.UrbanMemoryModule:Register_Delegate_RefreshCoreCollectionUI_SubmitData(self, self.UpdateSubmitDataWidget)
    self.BindSubmitGetRewardID = self.UrbanMemoryModule:Register_Delegate_RefreshCoreCollectionUI_LevelReward(self, self.OnReceiveRewardResult)
    self.BindSubmitLvUpID = self.UrbanMemoryModule:Register_Delegate_UrbanMemory_LevelUp(self, self.NoticeUrbanMemoryLvUp)
  end
  self.CurUrbanMemoryID = nil
  self.CurUrbNpcInstanceID = nil
  self.CurCoreItemNum = nil
  self:LoadUrbanMemoryConfig()
end

function s_BW_CUI_UrbanMemorySubmitSystem:OnUnInitialize()
  self.SubmitSession = nil
  self.TimerEvent_CameraAnimation:Reset()
  self.TimerEvent_CameraAnimation:UnBind()
  self:ClearSubmitCamera()
  if self.BindSubmitAllDataID then
    self.UrbanMemoryModule:UnRegister_Delegate_RefreshCoreCollectionUI_AllData(self.BindSubmitAllDataID)
    self.BindSubmitAllDataID = nil
  end
  if self.BindSubmitUpdateID then
    self.UrbanMemoryModule:UnRegister_Delegate_RefreshCoreCollectionUI_SubmitData(self.BindSubmitUpdateID)
    self.BindSubmitUpdateID = nil
  end
  if self.BindSubmitGetRewardID then
    self.UrbanMemoryModule:UnRegister_Delegate_RefreshCoreCollectionUI_LevelReward(self.BindSubmitGetRewardID)
    self.BindSubmitGetRewardID = nil
  end
  if self.BindSubmitLvUpID then
    self.UrbanMemoryModule:UnRegister_Delegate_UrbanMemory_LevelUp(self.BindSubmitLvUpID)
    self.BindSubmitLvUpID = nil
  end
  self.UrbanMemoryConfigMap = nil
  self.CurUrbanMemoryID = nil
  self.CurCoreItemNum = nil
  self.CurUrbNpcInstanceID = nil
end

function s_BW_CUI_UrbanMemorySubmitSystem:TryExitSystem()
  local Session = self.SubmitSession
  if Session and Session.Exiting then
    return
  end
  if self.HandleProxy ~= nil and self.HandleProxy:TryExitSystem() and Session and self.SubmitSession == Session then
    Session.Exiting = true
    Session.WidgetReady = false
    self.TimerEvent_CameraAnimation:Reset()
    self:FinishSubmitActivation(Session)
  end
end

function s_BW_CUI_UrbanMemorySubmitSystem:FinishSubmitActivation(Session)
  if not Session or self.SubmitSession ~= Session or Session.ActiveFinished then
    return
  end
  Session.ActiveFinished = true
  self.HandleProxy:OnSystemFunctionActiveFinish()
end

function s_BW_CUI_UrbanMemorySubmitSystem:OnSubmitWidgetReady()
  local Session = self.SubmitSession
  if Session and not Session.Exiting and Session.WidgetOpened then
    Session.WidgetReady = true
  end
end

function s_BW_CUI_UrbanMemorySubmitSystem:IsSubmitWidgetReady()
  local Session = self.SubmitSession
  return nil ~= Session and not Session.Exiting and Session.WidgetReady == true and nil == Session.PendingOperation
end

function s_BW_CUI_UrbanMemorySubmitSystem:OnCoreTick(DeltaTime)
  self.TimerEvent_CameraAnimation:TickEvent(DeltaTime)
end

function s_BW_CUI_UrbanMemorySubmitSystem:OnCameraAnimEnd(Session)
  if self.SubmitSession ~= Session or Session.Exiting or Session.WaitingData or Session.WidgetOpened then
    return
  end
  Session.WidgetOpened = true
  self.ViewModel:OpenWidget("UMG_UrbanMemoryUI_Submit_Main")
end

function s_BW_CUI_UrbanMemorySubmitSystem:StartCameraIn(NpcInstanceID, CameraStyleConfigID, Session)
  if not self.UrbanMemoryCameraInParamTable then
    self.UrbanMemoryCameraInParamTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_UrbanMemoryCameraInParamTable)
  end
  local CameraData = self.UrbanMemoryCameraInParamTable[CameraStyleConfigID]
  if not CameraData then
    _SP.Logger.Log("s_BW_CUI_UrbanMemorySubmitSystem:StartCameraIn: UrbanMemoryCameraInParamTable is nil")
    self:OnCameraAnimEnd(Session)
    return false
  end
  if not (CameraData.BlendInTime and CameraData.BlendOutTime and CameraData.FOV and CameraData.OffsetPosition) or not CameraData.RelativeRotation then
    _SP.Logger.LogError("s_BW_CUI_UrbanMemorySubmitSystem:StartCameraIn: CameraData fields are incomplete, CameraStyleConfigID: " .. tostring(CameraStyleConfigID))
    self:OnCameraAnimEnd(Session)
    return false
  end
  local TotalTime = CameraData.BlendInTime + CameraData.BlendOutTime
  self.TimerEvent_CameraAnimation:Reset()
  self.TimerEvent_CameraAnimation:Bind(self, self.OnCameraAnimEnd, Session)
  self.TimerEvent_CameraAnimation:Start(false, TotalTime)
  local NpcWorldPosition = _SP.BaseType.FVector:new(CameraData.NPCWorldPosition.x, CameraData.NPCWorldPosition.y, CameraData.NPCWorldPosition.z)
  local NpcWorldRotation = _SP.BaseType.FRotator:new(CameraData.NPCWorldRotation.pitch, CameraData.NPCWorldRotation.yaw, CameraData.NPCWorldRotation.roll)
  local NPCTransform = _SP.TypeConversion.NewTransform(NpcWorldPosition, NpcWorldRotation)
  local TargetPosition = _SP.BaseType.FVector:new(CameraData.OffsetPosition.x, CameraData.OffsetPosition.y, CameraData.OffsetPosition.z)
  local TargetRotation = _SP.BaseType.FRotator:new(CameraData.RelativeRotation.pitch, CameraData.RelativeRotation.yaw, CameraData.RelativeRotation.roll)
  local CameraRelativeTransform = _SP.TypeConversion.NewTransform(TargetPosition, TargetRotation)
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManagerModule then
    self.bHideCurrentCharacter = true
    RoleManagerModule:HideCurrentCharacter()
  end
  self.AnimCameraID = _SP.CameraSystem:ActivateAnimCameraBySinglePoint(NPCTransform, CameraData.FOV, CameraRelativeTransform, CameraData.BlendInTime, CameraData.BlendOutTime)
end

function s_BW_CUI_UrbanMemorySubmitSystem:OnSystemFunctionActive(Params)
  self.TimerEvent_CameraAnimation:Reset()
  self:ClearSubmitCamera()
  local Session = {WaitingData = true}
  self.SubmitSession = Session
  self.CurUrbNpcInstanceID = nil
  self.CameraStyleConfigID = nil
  if Params.ActiveParams and Params.ActiveParams.CoreCollectionSubmitUI and Params.ActiveParams.CoreCollectionSubmitUI.Type then
    self.CurUrbanMemoryID = Params.ActiveParams.CoreCollectionSubmitUI.Type
    self.CurUrbNpcInstanceID = Params.ActiveParams.CoreCollectionSubmitUI.Group
    self.CameraStyleConfigID = Params.ActiveParams.CoreCollectionSubmitUI.StyleConfigID
  elseif Params.ActiveParams and Params.ActiveParams.SystemJump and Params.ActiveParams.SystemJump.IntArgs[1] then
    self.CurUrbanMemoryID = Params.ActiveParams.SystemJump.IntArgs[1]
  else
    _SP.Logger.LogError("s_BW_CUI_UrbanMemorySubmitSystem:OnSystemFunctionActive - Params.ActiveParams is Invalid!")
    self:TryExitSystem()
    return
  end
  self.UrbanMemoryModule:Send_CS_URBAN_MEMORY_GET_DATA_Req(Session)
end

function s_BW_CUI_UrbanMemorySubmitSystem:OnOpenUrbanSubmitWidget(result, RequestToken)
  local Session = self.SubmitSession
  if not Session or RequestToken ~= Session or Session.Exiting or not Session.WaitingData then
    return
  end
  Session.WaitingData = false
  if 0 ~= result then
    _SP.Logger.Log("s_BW_CUI_UrbanMemorySubmitSystem:OnOpenUrbanSubmitWidget: result is not 0")
    self:TryExitSystem()
    return
  end
  if not self.CurUrbanMemoryID then
    _SP.Logger.Log("s_BW_CUI_UrbanMemorySubmitSystem:OnOpenUrbanSubmitWidget: CurUrbanMemoryID is nil")
    self:TryExitSystem()
    return
  end
  local UrbanMemoryConfig = self.UrbanMemoryConfigMap and self.UrbanMemoryConfigMap[self.CurUrbanMemoryID]
  if not UrbanMemoryConfig then
    _SP.Logger.Log("s_BW_CUI_UrbanMemorySubmitSystem:OnOpenUrbanSubmitWidget: UrbanMemoryConfig is nil, CurUrbanMemoryID is , Widget can not open" .. tostring(self.CurUrbanMemoryID))
    self:TryExitSystem()
    return
  end
  if not UrbanMemoryConfig.SubmitItemID then
    _SP.Logger.Log("s_BW_CUI_UrbanMemorySubmitSystem:OnOpenUrbanSubmitWidget: SubmitItemID is nil , Widget can not open")
    self:TryExitSystem()
    return
  end
  local playerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if playerDetailDataModule then
    self.CurCoreItemNum = playerDetailDataModule:GetItemCount(UrbanMemoryConfig.SubmitItemID) or 0
  end
  if self.CurUrbNpcInstanceID then
    local NpcInstanceID = self.CurUrbNpcInstanceID
    self.CurUrbNpcInstanceID = nil
    self:StartCameraIn(NpcInstanceID, self.CameraStyleConfigID, Session)
  else
    self:OnCameraAnimEnd(Session)
  end
  self:FinishSubmitActivation(Session)
end

function s_BW_CUI_UrbanMemorySubmitSystem:OnSystemFunctionDeActive(Params)
  self.SubmitSession = nil
  self.TimerEvent_CameraAnimation:Reset()
  self.CurUrbNpcInstanceID = nil
  self.CurUrbanMemoryID = nil
  self.CurCoreItemNum = nil
  local Controller = self.ViewModel:GetWidgetLuaObject("UMG_UrbanMemoryUI_Submit_Main")
  local bWidgetShown = Controller and Controller.bIsShow
  self:ClearSubmitCamera()
  self.ViewModel:CloseWidget("UMG_UrbanMemoryUI_Submit_Main")
  if not bWidgetShown then
    self.HandleProxy:OnSystemFunctionDeActiveFinish()
  end
end

function s_BW_CUI_UrbanMemorySubmitSystem:ClearSubmitCamera()
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManagerModule and self.bHideCurrentCharacter then
    self.bHideCurrentCharacter = false
    RoleManagerModule:ShowCurrentCharacter()
  end
  if self.AnimCameraID then
    _SP.CameraSystem:DeactivateAnimCamera(self.AnimCameraID)
    self.AnimCameraID = nil
  end
end

function s_BW_CUI_UrbanMemorySubmitSystem:UpdateSubmitDataWidget(result, SubmitItemData)
  local Session = self.SubmitSession
  if not Session or Session.Exiting or Session.PendingOperation ~= "Submit" then
    return
  end
  Session.PendingOperation = nil
  self:RefreshSubmitDataWidget(result, SubmitItemData)
end

function s_BW_CUI_UrbanMemorySubmitSystem:RefreshSubmitDataWidget(result, SubmitItemData)
  if 0 ~= result or not self.UrbanMemoryConfigMap then
    _SP.Logger.LogWarn("s_BW_CUI_UrbanMemorySubmitSystem:UpdateSubmitDataWidget: result is not 0, UrbanMemoryConfigMap is nil")
    return
  end
  local UrbanMemoryConfig = self.UrbanMemoryConfigMap[self.CurUrbanMemoryID]
  if not UrbanMemoryConfig then
    _SP.Logger.LogWarn("s_BW_CUI_UrbanMemorySubmitSystem:UpdateSubmitDataWidget: UrbanMemoryConfig is nil")
    return
  end
  for _, v in pairs(SubmitItemData) do
    if v.ItemID == UrbanMemoryConfig.SubmitItemID then
      self.CurCoreItemNum = self.CurCoreItemNum - v.Count
    end
  end
  local CollectionSubmitLua = self.ViewModel:GetWidgetLuaObject("UMG_UrbanMemoryUI_Submit_Main")
  if CollectionSubmitLua then
    CollectionSubmitLua:RefreshAfterSubmit()
  end
end

function s_BW_CUI_UrbanMemorySubmitSystem:OnReceiveRewardResult(result, urban_memory_id, LevelList)
  local Session = self.SubmitSession
  if not Session or Session.Exiting or Session.PendingOperation ~= "Reward" then
    return
  end
  Session.PendingOperation = nil
  self:OpenCommonObtainWidget(result, urban_memory_id, LevelList)
end

function s_BW_CUI_UrbanMemorySubmitSystem:OpenCommonObtainWidget(result, urban_memory_id, LevelList)
  local Session = self.SubmitSession
  if not Session or Session.Exiting or self.CurUrbanMemoryID ~= urban_memory_id then
    return
  end
  if 0 ~= result then
    _SP.Logger.LogWarn("s_BW_CUI_UrbanMemorySubmitSystem:OpenCommonObtainWidget: result is not 0")
    return
  end
  local Config = self.UrbanMemoryConfigMap[urban_memory_id]
  if not Config then
    _SP.Logger.LogWarn("s_BW_CUI_UrbanMemorySubmitSystem:OpenCommonObtainWidget: Config is nil")
    return
  end
  local RewardDict = {}
  for _, lv in pairs(LevelList) do
    local value = Config.LevelConfig[lv]
    for _, value in pairs(value.RewardList) do
      if RewardDict[value.RewardID] ~= nil then
        RewardDict[value.RewardID] = RewardDict[value.RewardID] + value.RewardNum
      else
        RewardDict[value.RewardID] = value.RewardNum
      end
    end
  end
  local RewardList = {}
  for id, num in pairs(RewardDict) do
    local RewardInfo = {}
    RewardInfo.id = id
    RewardInfo.num = num
    table.insert(RewardList, RewardInfo)
  end
  local CurLevel = LevelList[#LevelList]
  local OldLevel = CurLevel - #LevelList
  local IsNewInfoBreak = self.UrbanMemoryModule:GetObserveCollectionNewInfoBreakState(self.CurUrbanMemoryID, OldLevel, CurLevel)
  local Data = {
    CurLevel = CurLevel,
    IsNewInfoBreak = IsNewInfoBreak,
    RewardList = RewardList
  }
  _SP.SystemFunctionController:SwitchMutexGroup("UrbanMemoryObtainItemsUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "UrbanMemoryObtainItemsUI", Data, false)
end

function s_BW_CUI_UrbanMemorySubmitSystem:NoticeUrbanMemoryLvUp(Reason, urban_memory_id, old_level, new_level)
  if Reason ~= _SP.MsgEnum.EnmLevelUpReason.ENM_LUR_REASON_OBSERVE then
    local LevelList = {}
    for i = old_level + 1, new_level do
      table.insert(LevelList, i)
    end
    self:OpenCommonObtainWidget(0, urban_memory_id, LevelList)
  end
end

function s_BW_CUI_UrbanMemorySubmitSystem:HasRewardToClaim()
  if self.UrbanMemoryModule then
    return self.UrbanMemoryModule:IsUrbanMemoryRewardCanBeClaimed(self.CurUrbanMemoryID)
  end
  return false
end

function s_BW_CUI_UrbanMemorySubmitSystem:HasRewardClaimedByLevel(UrbanMemoryLevel)
  if self.UrbanMemoryModule then
    return self.UrbanMemoryModule:GetUrbanMemoryRewardStateByLevel(self.CurUrbanMemoryID, UrbanMemoryLevel)
  end
  return false
end

function s_BW_CUI_UrbanMemorySubmitSystem:ReceiveReward(UrbanMemoryID)
  if self.UrbanMemoryModule and self:IsSubmitWidgetReady() and UrbanMemoryID == self.CurUrbanMemoryID then
    self.SubmitSession.PendingOperation = "Reward"
    self.UrbanMemoryModule:Send_CS_URBAN_MEMORY_CLAIM_LEVEL_REWARD_REQUEST_Req(UrbanMemoryID)
  end
end

function s_BW_CUI_UrbanMemorySubmitSystem:SubmitCoreItem(UrbanMemoryID, SubmitItemID, ItemCount)
  if not self:IsSubmitWidgetReady() or UrbanMemoryID ~= self.CurUrbanMemoryID then
    return
  end
  if self.UrbanMemoryModule then
    self.SubmitSession.PendingOperation = "Submit"
    local ItemList = {
      {item_id = SubmitItemID, count = ItemCount}
    }
    self.UrbanMemoryModule:Send_CS_URBAN_MEMORY_SUBMIT_REQUEST_Req(UrbanMemoryID, ItemList)
  else
    _SP.Logger.Log("s_BW_CUI_UrbanMemorySubmitSystem:SubmitCoreItem: UrbanMemoryModule is nil")
  end
end

function s_BW_CUI_UrbanMemorySubmitSystem:GetLatestUrbanMemoryData()
  local UrbanMemoryConfig = self.UrbanMemoryConfigMap[self.CurUrbanMemoryID]
  local CurLevel, CurExp = self.UrbanMemoryModule:GetUrbanMemoryExpAndLevelByID(self.CurUrbanMemoryID)
  local SreverData = {
    CurLevel = CurLevel,
    CurExp = CurExp,
    CurCoreItemNum = self.CurCoreItemNum
  }
  return SreverData, UrbanMemoryConfig
end

function s_BW_CUI_UrbanMemorySubmitSystem:GetMaxRewardLevel()
  local UrbanMemoryModule = self:GetOtherSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    _SP.Logger.LogWarn("s_BW_CUI_UrbanMemorySubmitSystem: UrbanMemoryModule is nil")
    return
  end
  local UrbanMemorySys = UrbanMemoryModule:GetSubModuleSystem("UrbanMemory")
  if not UrbanMemorySys then
    _SP.Logger.LogWarn("s_BW_CUI_UrbanMemorySubmitSystem: UrbanMemorySys is nil")
    return
  end
  return UrbanMemorySys:GetUrbanMemoryMaxLevelOfRewardStateIsTrue(self.CurUrbanMemoryID)
end

function s_BW_CUI_UrbanMemorySubmitSystem:GetRewardStateByLevel(UrbanMemoryLevel)
  local CurMaxGetRewardLevel = self:GetMaxRewardLevel() or 0
  local IsClaimed = self:HasRewardClaimedByLevel(UrbanMemoryLevel)
  if IsClaimed then
    return self.SubModuleConfig.RewardStateEnum.Claimed
  elseif UrbanMemoryLevel > CurMaxGetRewardLevel then
    return self.SubModuleConfig.RewardStateEnum.Unfinished
  else
    return self.SubModuleConfig.RewardStateEnum.Claimable
  end
end

function s_BW_CUI_UrbanMemorySubmitSystem:LoadUrbanMemoryConfig()
  self.UrbanMemoryConfigMap = {}
  local UrbanMemoryTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_UrbanMemoryTable)
  for UrbanMemoryID, _ in pairs(UrbanMemoryTable) do
    self.UrbanMemoryConfigMap[UrbanMemoryID] = self:GetUrbanMemoryDataByID(UrbanMemoryID)
  end
  self.UrbanMemoryCameraInParamTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_UrbanMemoryCameraInParamTable)
end

function s_BW_CUI_UrbanMemorySubmitSystem:GetUrbanMemoryDataByID(UrbanMemoryID)
  local UrbanMemoryConfig = {}
  local CoreCollection = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_UrbanMemoryTable, UrbanMemoryID)
  UrbanMemoryConfig.UrbanMemoryID = UrbanMemoryID
  UrbanMemoryConfig.UrbanMemoryName = CoreCollection.UrbanMemoryName
  UrbanMemoryConfig.UrbanMemoryIcon = CoreCollection.UrbanMemoryIcon
  UrbanMemoryConfig.LevelUpSeq = CoreCollection.LevelUpSeq
  local CoreCollection = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UrbanMemoryTable, UrbanMemoryID)
  local SubmitItemID = CoreCollection.SubmitItemGroup[1]
  UrbanMemoryConfig.SubmitItemID = SubmitItemID or 0
  local ItemConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, SubmitItemID)
  if ItemConfig then
    UrbanMemoryConfig.Quality = ItemConfig.Rare
  else
    UrbanMemoryConfig.Quality = _SP.DataManager.DataEnumTypeConfig.ItemRare.White
  end
  local CoreCollectionLevelGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_UrbanMemoryLevelGroupTable)
  local LevelConfig = {}
  for _, LevelInfo in pairs(CoreCollectionLevelGroupTable) do
    if LevelInfo.UrbanMemoryID == UrbanMemoryID then
      local Lv = LevelInfo.UrbanMemoryLevel
      local LevelObject = {}
      LevelObject.LevelMaxExp = LevelInfo.LevelExp
      LevelObject.RewardList = {}
      for _, RewardStr in pairs(LevelInfo.LevelRewardItem) do
        local RewardInfo = {}
        local SplitArray = _SP.SPUtil.split(RewardStr, "=")
        local RewardID = tonumber(SplitArray[1])
        local RewardNum = tonumber(SplitArray[2])
        RewardInfo.RewardID = RewardID
        RewardInfo.RewardNum = RewardNum
        table.insert(LevelObject.RewardList, RewardInfo)
      end
      LevelConfig[Lv] = LevelObject
    end
  end
  UrbanMemoryConfig.LevelConfig = LevelConfig
  return UrbanMemoryConfig
end

function s_BW_CUI_UrbanMemorySubmitSystem:GMUpdateSubmitDataWidget(SubmitItemData)
  if self.SubmitSession and not self.SubmitSession.Exiting then
    self:RefreshSubmitDataWidget(0, SubmitItemData)
  end
end

return s_BW_CUI_UrbanMemorySubmitSystem

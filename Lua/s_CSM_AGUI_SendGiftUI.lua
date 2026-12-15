local s_CSM_AGUI_SendGiftUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AGUI_SendGiftUI:OnConstruct()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.AffinityGiftUI,
    AudioID = 0
  })
  self.SwitcherHandle = nil
  self.WaitingListKey = "AffinitySendGiftUI_ReqAllAffinityInfo"
  self.WaitingListHandle = nil
  self.CurrentCharacterUniqueID = 0
  self.CurrentCharacterID = 0
  self.CurrentCharacterAffinityData = nil
  self.CurrentUIAffinityProgressData = nil
  self.CharacterMaxSendGiftTimes = 0
  self.CharacterRemainingExtraGiftTimes = 0
  self.MaxSendGiftTimes = 0
  self.RemainingGiftTimes = 0
  self.CharacterRemainingGiftTimes = 0
  self.TaskGiftQuota = 0
  self.EffectiveRemainingGiftTimes = 0
  self.AffinityLevelAndExpDatas = nil
  self.PreferGiftsData = {}
  self.BagGiftItemList = {}
  self.SelectGiftItemList = {}
  self.ReturnGiftItemList = {}
  self.OldLevelWhenActiveSystem = 0
  self.OldExpWhenActiveSystem = 0
  self.bUseTempAssistantNPC = false
  self.NPCInstanceID = -1
  self.bNeedOpenDialogueUI = false
  self.bHideCurrentCharacter = false
  self.OnAffinityGiftUISystemDataChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DefaultCameraPosition = _SP.BaseType.FVector:new(80, 0, 120)
  self.DefaultCameraRotation = _SP.BaseType.FRotator:new(0, -180, 0)
  self.CameraPosition = self.DefaultCameraPosition
  self.CameraRotation = self.DefaultCameraRotation
  self.PerformCameraPosition = self.DefaultCameraPosition
  self.PerformCameraRotation = self.DefaultCameraRotation
  self.GMCameraPosition = nil
  self.GMCameraRotation = nil
  self.GMPerformCameraPosition = nil
  self.GMPerformCameraRotation = nil
  self.TimerEvent_CameraAnimation = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_CameraAnimation:Bind(self, self.OnCameraAnimEnd)
  self.BoolPlayingHideUI = false
end

function s_CSM_AGUI_SendGiftUI:OnInitialize()
  self.AffinityModule = self:GetOtherSubModule("Affinity")
  self.AffinitySystem = self.AffinityModule:GetAffinitySystem()
  self.BindIDOnAllAffinityChanged = self.AffinityModule:RegisterOnAllAffinityChanged(self, self.OnAllAffinityChanged)
  self.BindIDOnAffinityChanged = self.AffinityModule:RegisterOnAffinityChanged(self, self.OnAffinityChanged)
  self.BindIDRecvSendGiftResult = self.AffinityModule:RegisterOnRecvSendGiftResult(self, self.OnRecvSendGiftResult)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:OnInitialize PlayerDetailDataModule is nil")
  end
  self.BagDataSystem = self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if not self.BagDataSystem then
    _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:OnInitialize BagDataSystem is nil")
  end
  self.BindIDOnBagItemChanged = self.PlayerDetailDataModule:RegisterOnBagItemChanged(self, self.OnBagItemChanged)
  self.BindIDOnAssistantNPCStateChanged = self.AffinityModule:RegisterOnAssistantNPCStateChanged(self, self.OnAssistantNPCStateChanged)
  self:InitSendGiftUIConfigs()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisConnectedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetDisconnected)
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetEstablish)
end

function s_CSM_AGUI_SendGiftUI:OnUnInitialize()
  self.SwitcherHandle = nil
  self.BoolPlayingHideUI = false
  if self.WaitingListHandle then
    _SP.Logger.Log("s_CSM_AGUI_SendGiftUI:OnUnInitialize WaitingList OnWaitingOver, Key:" .. self.WaitingListKey)
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  if self.AffinityModule then
    if self.BindIDOnAllAffinityChanged then
      self.AffinityModule:UnRegisterOnAllAffinityChanged(self.BindIDOnAllAffinityChanged)
      self.BindIDOnAllAffinityChanged = nil
    end
    if self.BindIDOnAffinityChanged then
      self.AffinityModule:UnRegisterOnAffinityChanged(self.BindIDOnAffinityChanged)
      self.BindIDOnAffinityChanged = nil
    end
    if self.BindIDRecvSendGiftResult then
      self.AffinityModule:UnRegisterOnRecvSendGiftResult(self.BindIDRecvSendGiftResult)
      self.BindIDRecvSendGiftResult = nil
    end
    if self.BindIDOnAssistantNPCStateChanged then
      self.AffinityModule:UnRegisterOnAssistantNPCStateChanged(self.BindIDOnAssistantNPCStateChanged)
      self.BindIDOnAssistantNPCStateChanged = nil
    end
  end
  self:ShowCurrentCharacter()
  self:DeactivateAnimCamera()
  if self.NetDisConnectedHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetDisConnectedHandle)
    self.NetDisConnectedHandle = nil
  end
  if self.NetOnEstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
    self.NetOnEstablishHandle = nil
  end
end

function s_CSM_AGUI_SendGiftUI:OnNetDisconnected()
  _SP.Logger.Log("[AffinityGiftUI] s_CSM_AGUI_SendGiftUI:OnNetDisconnected")
end

function s_CSM_AGUI_SendGiftUI:OnNetEstablish()
  _SP.Logger.Log("[AffinityGiftUI] s_CSM_AGUI_SendGiftUI:OnNetEstablish")
  if self.AffinityModule then
    self.AffinityModule:ReqAllAffinityInfo()
  end
end

function s_CSM_AGUI_SendGiftUI:OnSystemFunctionLoad(Params, WaitingList)
  _SP.Logger.Log("s_CSM_AGUI_SendGiftUI:OnSystemFunctionLoad WaitingList RegisterWaitingList Key:" .. self.WaitingListKey)
  self.AffinityModule:ReqAllAffinityInfo()
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList(self.WaitingListKey)
  end
end

function s_CSM_AGUI_SendGiftUI:OnCoreTick(DeltaTime)
  self.TimerEvent_CameraAnimation:TickEvent(DeltaTime)
end

function s_CSM_AGUI_SendGiftUI:OnCameraAnimEnd()
  _SP.Logger.LogFormat("[AffinityGiftUI] s_CSM_AGUI_SendGiftUI:OnCameraAnimEnd bNeedOpenDialogueUI:%s", tostring(self.bNeedOpenDialogueUI))
  if self.bNeedOpenDialogueUI then
    self.ViewModel:OpenWidget("UMG_AffinityUI_Dialogue")
    self.bNeedOpenDialogueUI = false
  end
end

function s_CSM_AGUI_SendGiftUI:InitSendGiftUIConfigs()
  local C_AffinityConstConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityConstConfig)
  if not C_AffinityConstConfig then
    _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:InitSendGiftUIConfigs cant find C_AffinityConstConfig")
    return
  end
  local PosString = C_AffinityConstConfig.CameraPosition
  if not _SP.SPUtil.IsNullOrEmpty(PosString) then
    local SplitArray = _SP.SPUtil.split(PosString, "#")
    if SplitArray and #SplitArray >= 3 then
      local X = tonumber(SplitArray[1]) or 0
      local Y = tonumber(SplitArray[2]) or 0
      local Z = tonumber(SplitArray[3]) or 0
      self.CameraPosition = _SP.BaseType.FVector:new(X, Y, Z)
    end
  end
  local RotString = C_AffinityConstConfig.CameraRotation or ""
  if not _SP.SPUtil.IsNullOrEmpty(RotString) then
    local SplitArray = _SP.SPUtil.split(RotString, "#")
    if SplitArray and #SplitArray >= 3 then
      local Pitch = tonumber(SplitArray[1]) or 0
      local Yaw = tonumber(SplitArray[2]) or 0
      local Roll = tonumber(SplitArray[3]) or 0
      self.CameraRotation = _SP.BaseType.FRotator:new(Pitch, Yaw, Roll)
    end
  end
  local PerformPosString = C_AffinityConstConfig.PerformCameraPosition
  if not _SP.SPUtil.IsNullOrEmpty(PerformPosString) then
    local SplitArray = _SP.SPUtil.split(PerformPosString, "#")
    if SplitArray and #SplitArray >= 3 then
      local X = tonumber(SplitArray[1]) or 0
      local Y = tonumber(SplitArray[2]) or 0
      local Z = tonumber(SplitArray[3]) or 0
      self.PerformCameraPosition = _SP.BaseType.FVector:new(X, Y, Z)
    end
  end
  local PerformRotString = C_AffinityConstConfig.PerformCameraRotation
  if not _SP.SPUtil.IsNullOrEmpty(PerformRotString) then
    local SplitArray = _SP.SPUtil.split(PerformRotString, "#")
    if SplitArray and #SplitArray >= 3 then
      local Pitch = tonumber(SplitArray[1]) or 0
      local Yaw = tonumber(SplitArray[2]) or 0
      local Roll = tonumber(SplitArray[3]) or 0
      self.PerformCameraRotation = _SP.BaseType.FRotator:new(Pitch, Yaw, Roll)
    end
  end
end

function s_CSM_AGUI_SendGiftUI:StartCameraIn(NpcInstanceID, bUsePerformPos)
  local SM_BW_InteractingObject = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  local PlayLocation = SM_BW_InteractingObject:GetInteractingObjectTransform(NpcInstanceID)
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManagerModule then
    self.bHideCurrentCharacter = true
    _SP.Logger.LogFormat("[AffinityGiftUI] s_CSM_AGUI_SendGiftUI:StartCameraIn bHideCurrentCharacter is true, HideCurrentCharacter")
    RoleManagerModule:HideCurrentCharacter()
  end
  if nil == PlayLocation then
    self:OnCameraAnimEnd()
    return false
  end
  self.TimerEvent_CameraAnimation:Start(false, 1)
  self:DeactivateAnimCamera()
  local StartPoint = self:_GetCharacterCameraTransform(bUsePerformPos)
  self.AnimCameraID = _SP.CameraSystem:ActivateAnimCameraBySinglePoint(PlayLocation, 90, StartPoint, 0.5, 0.5)
  _SP.Logger.LogFormat("[AffinityGiftUI] s_CSM_AGUI_SendGiftUI:StartCameraIn self.AnimCameraID:%s", tostring(self.AnimCameraID))
end

function s_CSM_AGUI_SendGiftUI:OnSystemFunctionActive(Params)
  _SP.Logger.Log("[AffinityGiftUI] s_CSM_AGUI_SendGiftUI:OnSystemFunctionActive")
  if self.AffinityModule and not self.BindIDOnAssistantNPCStateChanged then
    self.BindIDOnAssistantNPCStateChanged = self.AffinityModule:RegisterOnAssistantNPCStateChanged(self, self.OnAssistantNPCStateChanged)
  end
  self.SwitcherHandle = Params.SwitcherHandle
  local TargetCharacterUID = 0
  if Params.ActiveParams and Params.ActiveParams.CharacterParams then
    TargetCharacterUID = tonumber(Params.ActiveParams.CharacterParams.CharacterUID) or 0
  end
  self:SetCurrentCharacterUniqueID(TargetCharacterUID)
  self:InitAffinityGiftUISystem()
  self.AffinityModule:UpdateTrackActionID()
  self.AffinityModule:TrackDataReport_Affinity_SendGiftExposure({
    fav_character_id = self.CurrentCharacterID,
    favorability_level = self.CurrentCharacterAffinityData and self.CurrentCharacterAffinityData.Level or 0,
    favorability_num_ceiling = self.CurrentUIAffinityProgressData and self.CurrentUIAffinityProgressData.MaxExp or 0,
    source = _SP.SystemFunctionController:GetAnotherSwitchingGroup("AffinityGiftUI")
  })
  self.bNeedOpenDialogueUI = true
  self.NPCInstanceID = Params.ActiveParams.CharacterParams.NpcInstanceID
  self:StartCameraIn(self.NPCInstanceID, false)
  if self.CurrentCharacterAffinityData and 0 == self.OldLevelWhenActiveSystem then
    self.OldLevelWhenActiveSystem = self.CurrentCharacterAffinityData.Level or 0
    self.OldExpWhenActiveSystem = self.CurrentCharacterAffinityData.Exp or 0
  end
end

function s_CSM_AGUI_SendGiftUI:OnSystemFunctionDeActive(Params)
  _SP.Logger.LogFormat("[AffinityGiftUI] s_CSM_AGUI_SendGiftUI:OnSystemFunctionDeActive AnimCameraID:%s", tostring(self.AnimCameraID))
  if self.CurrentCharacterUniqueID and self.CurrentCharacterUniqueID > 0 then
    self.AffinityModule:ReqStopPerformSendGiftResult(self.CurrentCharacterUniqueID)
  end
  self:TryShowReturnGiftPopup()
  self.bNeedOpenDialogueUI = false
  self.ViewModel:CloseWidget("UMG_AffinityUI_GiftGiving_MainUI")
  self.ViewModel:CloseWidget("UMG_AffinityUI_Dialogue")
  self:HandleAffinityChangedUINotify(_SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_GIFT, self.OldLevelWhenActiveSystem, self.OldExpWhenActiveSystem)
  self.OldLevelWhenActiveSystem = 0
  self.OldExpWhenActiveSystem = 0
  self.CurrentCharacterUniqueID = 0
  self.AffinityModule:OnExitSendGiftUI()
  self.CurrentCharacterID = 0
  self.bUseTempAssistantNPC = false
  if self.AffinityModule and self.BindIDOnAssistantNPCStateChanged then
    self.AffinityModule:UnRegisterOnAssistantNPCStateChanged(self.BindIDOnAssistantNPCStateChanged)
    self.BindIDOnAssistantNPCStateChanged = nil
  end
  self:ShowCurrentCharacter()
  self:DeactivateAnimCamera()
end

function s_CSM_AGUI_SendGiftUI:TryExitSystem()
  if self.SwitcherHandle ~= nil then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_AGUI_SendGiftUI:OnAllAffinityChanged()
  _SP.Logger.Log("s_CSM_AGUI_SendGiftUI:OnAllAffinityChanged")
  if self.WaitingListHandle then
    _SP.Logger.Log("s_CSM_AGUI_SendGiftUI:OnAllAffinityChanged WaitingList OnWaitingOver Key: " .. self.WaitingListKey)
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  if self.CurrentCharacterUniqueID > 0 then
    self:UpdateCurrentCharacterAffinityData()
    if self.CurrentCharacterAffinityData then
      self.OldLevelWhenActiveSystem = self.CurrentCharacterAffinityData.Level or 0
      self.OldExpWhenActiveSystem = self.CurrentCharacterAffinityData.Exp or 0
    end
    self:UpdateCurrentAffinityProgressData()
    self.OnAffinityGiftUISystemDataChanged:Broadcast()
  end
end

function s_CSM_AGUI_SendGiftUI:OnAffinityChanged(UniqueID, CharacterID)
  local AffinityData = self.AffinityModule:GetAffinityData(UniqueID)
  if not AffinityData then
    _SP.Logger.LogWarn(" s_CSM_AGUI_SendGiftUI:OnAffinityChanged cant find AffinityData, UniqueID:%d", UniqueID)
    return
  end
  if UniqueID == self.CurrentCharacterUniqueID then
    self:UpdateCurrentCharacterAffinityData()
    self:UpdateCurrentAffinityProgressData()
    self.OnAffinityGiftUISystemDataChanged:Broadcast()
  end
end

function s_CSM_AGUI_SendGiftUI:OnRecvSendGiftResult(UniqueID, bHasPreferGift, GiftItemList)
  if UniqueID ~= self.CurrentCharacterUniqueID then
    _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:OnRecvSendGiftResult uniqueid:%d ~= self.CurrentCharacterUniqueID:%d ", UniqueID, self.CurrentCharacterUniqueID)
    return
  end
  self:InitAffinityGiftUISystem()
  self.OnAffinityGiftUISystemDataChanged:Broadcast()
  local bHasReturnGift = _SP.SPUtil.CountTableNum(GiftItemList) > 0
  self.ReturnGiftItemList = GiftItemList
  self.AffinityModule:ReqStartPerformSendGiftResult(UniqueID, bHasPreferGift, bHasReturnGift)
end

function s_CSM_AGUI_SendGiftUI:OnBagItemChanged(ChangedItemDataList)
  self:UpdateAffinityGiftItemList()
end

function s_CSM_AGUI_SendGiftUI:OnAssistantNPCStateChanged(UniqueID, bIsStart, bNeedCameraAnim)
  if bIsStart then
    self.bNeedOpenDialogueUI = false
  end
  if false ~= bNeedCameraAnim then
    self:StartCameraIn(self.NPCInstanceID, bIsStart)
  end
  _SP.Logger.LogFormat("[AffinityGiftUI] s_CSM_AGUI_SendGiftUI:OnAssistantNPCStateChanged UniqueID:%d, bIsStart:%s, bNeedOpenDialogueUI:%s", UniqueID, tostring(bIsStart), tostring(self.bNeedOpenDialogueUI))
  local UMG_AffinityUI_GiftGiving_MainUI = self.ViewModel:GetWidgetLuaObject("UMG_AffinityUI_GiftGiving_MainUI")
  if not UMG_AffinityUI_GiftGiving_MainUI then
    _SP.Logger.LogWarn("[AffinityGiftUI] s_CSM_AGUI_SendGiftUI:OnAssistantNPCStateChanged cant find UMG_AffinityUI_GiftGiving_MainUI")
    return
  end
  if bIsStart then
    UMG_AffinityUI_GiftGiving_MainUI:PlayAnimation("HideUI")
    self.BoolPlayingHideUI = true
  else
    UMG_AffinityUI_GiftGiving_MainUI:PlayAnimation("ShowUI")
    self:TryShowReturnGiftPopup()
    self.BoolPlayingHideUI = false
  end
end

function s_CSM_AGUI_SendGiftUI:InitAffinityGiftUISystem()
  self:UpdateCurrentCharacterAffinityData()
  self:UpdateCurrentAffinityProgressData()
  self:UpdateAffinityGiftItemList()
end

function s_CSM_AGUI_SendGiftUI:UpdateCurrentCharacterAffinityData()
  self.CurrentCharacterAffinityData = self.AffinityModule:GetAffinityData(self.CurrentCharacterUniqueID)
  if not self.CurrentCharacterAffinityData then
    _SP.Logger.LogError("s_CSM_AGUI_SendGiftUI:InitAffinityGiftSystem cant find AffinityData UniqueID:%d", self.CurrentCharacterUniqueID)
    return
  end
  self.CurrentCharacterID = self.CurrentCharacterAffinityData.CharacterID
  self.MaxSendGiftTimes = self.AffinitySystem:GetMaxSendGiftTimes()
  self.CharacterMaxSendGiftTimes = self.AffinitySystem:GetCharacterMaxSendGiftTimes()
  self.CurSendGiftTimes = self.AffinitySystem:GetCurSendGiftTimes()
  self.RemainingGiftTimes = self.AffinitySystem:GetRemainingSendGiftTimes()
  self.CharacterRemainingExtraGiftTimes = self.CurrentCharacterAffinityData.RemainingExtraGiftTimes
  self.CharacterRemainingGiftTimes = self.CurrentCharacterAffinityData.RemainingGiftTimes
  self.TaskGiftQuota = self.AffinitySystem:GetTaskGiftQuota(self.CurrentCharacterID)
  self.EffectiveRemainingGiftTimes = math.max(0, math.min(self.RemainingGiftTimes, self.CharacterRemainingGiftTimes + self.CharacterRemainingExtraGiftTimes)) + self.TaskGiftQuota
  _SP.Logger.LogFormat("[AffinityGiftUI] s_CSM_AGUI_SendGiftUI:UpdateCurrentCharacterAffinityData UniqueID:%d, CharacterID:%d, DailyRemaining:%d, CharacterRemaining:%d, CharacterExtraRemaining:%d, TaskGiftQuota:%d, EffectiveRemaining:%d", self.CurrentCharacterUniqueID, self.CurrentCharacterID, self.RemainingGiftTimes, self.CharacterRemainingGiftTimes, self.CharacterRemainingExtraGiftTimes, self.TaskGiftQuota, self.EffectiveRemainingGiftTimes)
  self.PreferGiftsData = self.AffinitySystem:GetCharacterPreferGiftsData(self.CurrentCharacterID)
end

function s_CSM_AGUI_SendGiftUI:UpdateCurrentAffinityProgressData()
  if not self.CurrentCharacterAffinityData then
    _SP.Logger.LogError("s_CSM_AGUI_SendGiftUI:UpdateCurrentCharacterDisplayData cant find AffinityData UniqueID:%d", self.CurrentCharacterUniqueID)
    return
  end
  self.CurrentUIAffinityProgressData = {
    UniqueID = self.CurrentCharacterAffinityData.UniqueID,
    CharacterID = self.CurrentCharacterID,
    Level = self.CurrentCharacterAffinityData.Level,
    Progress = 0,
    CurrentExp = self.CurrentCharacterAffinityData.Exp,
    MaxExp = 0,
    bMaxLevel = self.CurrentCharacterAffinityData.bMaxLevel,
    bNeedFinishTask = false,
    BreakTaskID = 0,
    ExpAddition = 0,
    bLostExp = false,
    bValid = false
  }
  local P_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityLevel)
  if not P_AffinityLevel then
    _SP.Logger.LogCfgError("P_AffinityLevel", nil, nil, "s_CSM_AGUI_SendGiftUI:UpdateCurrentCharacterDisplayData P_AffinityLevel is nil")
    return
  end
  self.AffinityLevelAndExpDatas = {}
  local MaxAffinityLevel = 0
  for _, ConfigRow in pairs(P_AffinityLevel) do
    if ConfigRow.CharacterID == self.CurrentCharacterID and ConfigRow.Level >= self.CurrentCharacterAffinityData.Level then
      MaxAffinityLevel = math.max(MaxAffinityLevel, ConfigRow.Level)
      local AffinityLevelExpCfgData = {
        Level = ConfigRow.Level,
        MaxExp = ConfigRow.Exp,
        bMaxLevel = ConfigRow.Level >= self.AffinityModule:GetMaxAffinityLevel(),
        bNeedFinishTask = ConfigRow.BreakTaskId and ConfigRow.BreakTaskId > 0 or false,
        BreakTaskID = ConfigRow.BreakTaskId or 0
      }
      self.AffinityLevelAndExpDatas[#self.AffinityLevelAndExpDatas + 1] = AffinityLevelExpCfgData
    end
  end
  table.sort(self.AffinityLevelAndExpDatas, function(A, B)
    return A.Level < B.Level
  end)
  self.CurrentUIAffinityProgressData = self.AffinityModule:GetUIAffinityProgressData(self.CurrentCharacterUniqueID)
  if not self.CurrentUIAffinityProgressData.bValid then
    _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:UpdateCurrentAffinityProgressData progress data is not valid UniqueID:%d, CharacterID:%d, Level:%d", self.CurrentCharacterAffinityData.UniqueID, self.CurrentCharacterAffinityData.CharacterID, self.CurrentCharacterAffinityData.Level)
  end
  if self.CurrentUIAffinityProgressData.bMaxLevel then
    _SP.Logger.LogFormat("s_CSM_AGUI_SendGiftUI:UpdateCurrentAffinityProgressData current character is max affinity level  UniqueID:%d, CharacterID:%d, Level:%d, Progress:%.2f", self.CurrentCharacterAffinityData.UniqueID, self.CurrentCharacterAffinityData.CharacterID, self.CurrentCharacterAffinityData.Level, self.CurrentUIAffinityProgressData.Progress)
  end
end

function s_CSM_AGUI_SendGiftUI:CalculateExpAddition(GiftItemList)
  if not self.CurrentCharacterAffinityData then
    _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:CalculateExpAddition cant find AffinityData UniqueID:%d", self.CurrentCharacterUniqueID)
    return 0
  end
  if not GiftItemList then
    _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:CalculateExpAddition GiftItemList is nil UniqueID:%d", self.CurrentCharacterUniqueID)
    return 0
  end
  local RemainingExtraGiftTimes = self.CharacterRemainingExtraGiftTimes
  local TotalGiftTimes = self:GetEffectiveRemainingGiftTimes()
  if TotalGiftTimes <= 0 then
    _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:CalculateExpAddition TotalGiftTimes <= 0 UniqueID:%d", self.CurrentCharacterUniqueID)
    return 0
  end
  local bHasPreferGift, ValidGiftItemList = self:FilterValidGiftItemList(GiftItemList)
  if not ValidGiftItemList then
    _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:CalculateExpAddition ValidGiftItemList is nil UniqueID:%d", self.CurrentCharacterUniqueID)
    return 0
  end
  local TempSendTimes = 0
  local TotalExpAddition = 0
  local ExtraExpRate = self.AffinitySystem:GetExtraExpRate()
  for _, AffinityGiftItem in ipairs(ValidGiftItemList) do
    if TotalGiftTimes < TempSendTimes then
      break
    end
    for SendCount = 1, AffinityGiftItem.ItemCount do
      local ExpAddtion = AffinityGiftItem.AffinityExp
      if RemainingExtraGiftTimes > 0 then
        RemainingExtraGiftTimes = RemainingExtraGiftTimes - 1
        ExpAddtion = ExpAddtion * (1 + ExtraExpRate)
      end
      TotalExpAddition = TotalExpAddition + ExpAddtion
      TempSendTimes = TempSendTimes + 1
      if TotalGiftTimes <= TempSendTimes then
        break
      end
    end
  end
  return TotalExpAddition
end

function s_CSM_AGUI_SendGiftUI:FilterValidGiftItemList(GiftItemList)
  local P_AffinityGift = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityGift)
  if not P_AffinityGift then
    _SP.Logger.LogCfgError("P_AffinityGift", self.CurrentCharacterUniqueID, nil, "s_CSM_AGUI_SendGiftUI:FilterValidGiftItemList P_AffinityGift is nil, CharacterUniqueID=%s", tostring(self.CurrentCharacterUniqueID))
    return false, nil
  end
  local bHasPreferGift = false
  local ValidGiftItemList = {}
  for _, v in pairs(GiftItemList) do
    local AffinityCommonItem = v
    if AffinityCommonItem.ItemID > 0 and AffinityCommonItem.ItemCount > 0 then
      local BagItemData = self.BagDataSystem:GetItemDataByID(AffinityCommonItem.ItemID)
      if not BagItemData then
        _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:FilterValidGiftItemList cant find gift item in BagData, ItemID:%d ", AffinityCommonItem.ItemID)
      else
        local AffinityGiftItem = {}
        AffinityGiftItem.ItemID = AffinityCommonItem.ItemID
        if AffinityCommonItem.ItemCount > BagItemData.item_num then
          _SP.Logger.LogFormat("s_CSM_AGUI_SendGiftUI:FilterValidGiftItemList gift item count > item_num in bag, ItemID:%d, ItemCount:%d, item_num:%d", AffinityCommonItem.ItemID, AffinityCommonItem.ItemCount, BagItemData.item_num)
          AffinityGiftItem.ItemCount = BagItemData.item_num
        else
          AffinityGiftItem.ItemCount = AffinityCommonItem.ItemCount
        end
        AffinityGiftItem.Rare = BagItemData.Rare
        if self.PreferGiftsData and self.PreferGiftsData[AffinityCommonItem.ItemID] then
          bHasPreferGift = true
          AffinityGiftItem.bPreferGift = true
          AffinityGiftItem.AffinityExp = self.PreferGiftsData[AffinityCommonItem.ItemID] or 0
        else
          AffinityGiftItem.bPreferGift = false
          if P_AffinityGift[AffinityCommonItem.ItemID] then
            AffinityGiftItem.AffinityExp = P_AffinityGift[AffinityCommonItem.ItemID].BasicValue
          else
            _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:FilterValidGiftItemList cant find gift item in P_AffinityGift, ItemID:%d ", AffinityCommonItem.ItemID)
            AffinityGiftItem.AffinityExp = 0
          end
        end
        ValidGiftItemList[#ValidGiftItemList + 1] = AffinityGiftItem
      end
    else
      _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:CalculateExpAddition gift item is invalid, ItemID:%d, ItemCount:%d", AffinityCommonItem.ItemID, AffinityCommonItem.ItemCount)
    end
  end
  if #ValidGiftItemList > 0 then
    table.sort(ValidGiftItemList, self.SortCommonAffinityGiftItemListFunc)
  end
  return bHasPreferGift, ValidGiftItemList
end

function s_CSM_AGUI_SendGiftUI:GetPreviewUIAffinityProgressData(GiftItemList)
  local PreviewUIAffinityProgressData = _SP.DeepCopyTable(self.CurrentUIAffinityProgressData, {})
  PreviewUIAffinityProgressData.bValid = false
  if not self.CurrentCharacterAffinityData then
    _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:GetPreviewUIAffinityProgressData cant find AffinityData UniqueID:%d", self.CurrentCharacterUniqueID)
    return PreviewUIAffinityProgressData
  end
  if not GiftItemList then
    _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:GetPreviewUIAffinityProgressData GiftItemList is nil UniqueID:%d", self.CurrentCharacterUniqueID)
    return PreviewUIAffinityProgressData
  end
  if self.CurrentUIAffinityProgressData.bMaxLevel then
    PreviewUIAffinityProgressData.bValid = true
    PreviewUIAffinityProgressData.bMaxLevel = true
    PreviewUIAffinityProgressData.Progress = 1
    PreviewUIAffinityProgressData.CurrentExp = 0
    PreviewUIAffinityProgressData.MaxExp = 0
    PreviewUIAffinityProgressData.ExpAddition = 0
    PreviewUIAffinityProgressData.bNeedFinishTask = false
    PreviewUIAffinityProgressData.bLostExp = true
    PreviewUIAffinityProgressData.BreakTaskID = 0
    _SP.Logger.LogFormat("s_CSM_AGUI_SendGiftUI:GetPreviewUIAffinityProgressData Affinity CharacterID:%d, UniqueID:%d, Already at Max Level:%d, CurrentExp:%d, MaxExp:%d, Progress:%.2f, bNeedFinishTask:%s, BreakTaskID:%d", self.CurrentCharacterID, self.CurrentCharacterUniqueID, PreviewUIAffinityProgressData.Level, PreviewUIAffinityProgressData.CurrentExp, PreviewUIAffinityProgressData.MaxExp, PreviewUIAffinityProgressData.Progress, tostring(PreviewUIAffinityProgressData.bNeedFinishTask), PreviewUIAffinityProgressData.BreakTaskID)
    return PreviewUIAffinityProgressData, 0
  end
  local TotalExpAddition = self:CalculateExpAddition(GiftItemList)
  if TotalExpAddition <= 0 then
    _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:GetPreviewUIAffinityProgressData TotalExpAddition <= 0 UniqueID:%d", self.CurrentCharacterUniqueID)
    return PreviewUIAffinityProgressData
  end
  local RemainingExp = TotalExpAddition
  local ActualExpAddition = 0
  PreviewUIAffinityProgressData.bValid = true
  for _, v in ipairs(self.AffinityLevelAndExpDatas) do
    local AffinityLevelExpCfgData = v
    if self.CurrentCharacterAffinityData.Level == AffinityLevelExpCfgData.Level then
      if AffinityLevelExpCfgData.bNeedFinishTask and not self:IsBreakTaskFinished(AffinityLevelExpCfgData.BreakTaskID) then
        PreviewUIAffinityProgressData.Level = AffinityLevelExpCfgData.Level
        PreviewUIAffinityProgressData.CurrentExp = 0
        PreviewUIAffinityProgressData.Progress = 1
        PreviewUIAffinityProgressData.MaxExp = AffinityLevelExpCfgData.MaxExp
        PreviewUIAffinityProgressData.bNeedFinishTask = true
        PreviewUIAffinityProgressData.BreakTaskID = AffinityLevelExpCfgData.BreakTaskID
        break
      end
      if self.CurrentCharacterAffinityData.Exp < AffinityLevelExpCfgData.MaxExp then
        if RemainingExp < AffinityLevelExpCfgData.MaxExp - self.CurrentCharacterAffinityData.Exp then
          PreviewUIAffinityProgressData.Level = AffinityLevelExpCfgData.Level
          PreviewUIAffinityProgressData.CurrentExp = self.CurrentCharacterAffinityData.Exp + RemainingExp
          PreviewUIAffinityProgressData.MaxExp = AffinityLevelExpCfgData.MaxExp
          PreviewUIAffinityProgressData.Progress = PreviewUIAffinityProgressData.CurrentExp / PreviewUIAffinityProgressData.MaxExp
          PreviewUIAffinityProgressData.bNeedFinishTask = false
          PreviewUIAffinityProgressData.BreakTaskID = 0
          PreviewUIAffinityProgressData.bMaxLevel = AffinityLevelExpCfgData.bMaxLevel
          ActualExpAddition = RemainingExp
          RemainingExp = 0
          break
        else
          ActualExpAddition = AffinityLevelExpCfgData.MaxExp - self.CurrentCharacterAffinityData.Exp
          RemainingExp = RemainingExp - (AffinityLevelExpCfgData.MaxExp - self.CurrentCharacterAffinityData.Exp)
        end
      end
    elseif self.CurrentCharacterAffinityData.Level < AffinityLevelExpCfgData.Level then
      if RemainingExp < 0 then
        break
      end
      if AffinityLevelExpCfgData.bMaxLevel then
        PreviewUIAffinityProgressData.Level = AffinityLevelExpCfgData.Level
        PreviewUIAffinityProgressData.bMaxLevel = true
        PreviewUIAffinityProgressData.CurrentExp = 0
        PreviewUIAffinityProgressData.MaxExp = AffinityLevelExpCfgData.MaxExp
        PreviewUIAffinityProgressData.Progress = 1
        PreviewUIAffinityProgressData.ExpAddition = 0
        PreviewUIAffinityProgressData.bNeedFinishTask = false
        PreviewUIAffinityProgressData.BreakTaskID = 0
        break
      end
      if AffinityLevelExpCfgData.bNeedFinishTask and not self:IsBreakTaskFinished(AffinityLevelExpCfgData.BreakTaskID) then
        PreviewUIAffinityProgressData.Level = AffinityLevelExpCfgData.Level
        PreviewUIAffinityProgressData.CurrentExp = 0
        PreviewUIAffinityProgressData.Progress = 0
        PreviewUIAffinityProgressData.MaxExp = AffinityLevelExpCfgData.MaxExp
        PreviewUIAffinityProgressData.bNeedFinishTask = true
        PreviewUIAffinityProgressData.BreakTaskID = AffinityLevelExpCfgData.BreakTaskID
        break
      else
        PreviewUIAffinityProgressData.Level = AffinityLevelExpCfgData.Level
        PreviewUIAffinityProgressData.MaxExp = AffinityLevelExpCfgData.MaxExp
        PreviewUIAffinityProgressData.bNeedFinishTask = false
        PreviewUIAffinityProgressData.BreakTaskID = 0
        PreviewUIAffinityProgressData.bMaxLevel = AffinityLevelExpCfgData.bMaxLevel
        if RemainingExp >= AffinityLevelExpCfgData.MaxExp then
          ActualExpAddition = ActualExpAddition + AffinityLevelExpCfgData.MaxExp
          RemainingExp = RemainingExp - AffinityLevelExpCfgData.MaxExp
          PreviewUIAffinityProgressData.Progress = 1
          PreviewUIAffinityProgressData.CurrentExp = AffinityLevelExpCfgData.MaxExp
        else
          ActualExpAddition = ActualExpAddition + RemainingExp
          if AffinityLevelExpCfgData.bMaxLevel then
            PreviewUIAffinityProgressData.CurrentExp = AffinityLevelExpCfgData.MaxExp
            PreviewUIAffinityProgressData.Progress = 1
          else
            PreviewUIAffinityProgressData.CurrentExp = RemainingExp
            PreviewUIAffinityProgressData.Progress = RemainingExp / AffinityLevelExpCfgData.MaxExp
          end
          RemainingExp = 0
          break
        end
      end
    end
  end
  PreviewUIAffinityProgressData.ExpAddition = ActualExpAddition
  PreviewUIAffinityProgressData.bLostExp = TotalExpAddition > ActualExpAddition
  _SP.Logger.LogFormat("s_CSM_AGUI_SendGiftUI:GetPreviewUIAffinityProgressData Affinity TotalExpAddition:%d, ActualExpAddition:%d, bLostExp:%s, CharacterID:%d, UniqueID:%d, CurrentLevel:%d, CurrentExp:%d, Progress:%.2f, NewLevel:%d, NewExp:%d, NewProgress:%.2f, bNeedFinishTask:%s, BreakTaskID:%d", TotalExpAddition, ActualExpAddition, tostring(PreviewUIAffinityProgressData.bLostExp), self.CurrentCharacterID, self.CurrentCharacterUniqueID, self.CurrentCharacterAffinityData.Level, self.CurrentCharacterAffinityData.Exp, self.CurrentUIAffinityProgressData.Progress, PreviewUIAffinityProgressData.Level, PreviewUIAffinityProgressData.CurrentExp, PreviewUIAffinityProgressData.Progress, tostring(PreviewUIAffinityProgressData.bNeedFinishTask), PreviewUIAffinityProgressData.BreakTaskID)
  return PreviewUIAffinityProgressData
end

function s_CSM_AGUI_SendGiftUI:UpdateAffinityGiftItemList()
  self.BagGiftItemList = self.PlayerDetailDataModule:GetItemListByShowType(self.ParentSubModule.SubModuleConfig.AffinityItemTypeList)
  self:SortBagGiftItemList(self.BagGiftItemList)
end

function s_CSM_AGUI_SendGiftUI:SortBagGiftItemList(BagGiftItemList)
  if not BagGiftItemList then
    return
  end
  for _, ItemData in ipairs(BagGiftItemList) do
    local ItemID = ItemData.ItemID
    local bPreferGift, AffinityExp = self.AffinitySystem:GetCharacterGiftPreferAndAffinityExp(self.CurrentCharacterID, ItemID)
    ItemData.bCanSendGift = self.AffinityModule:CanSendGiftToCharacter(self.CurrentCharacterID, ItemID)
    ItemData.bPreferGift = bPreferGift
    ItemData.AffinityExp = AffinityExp
  end
  table.sort(BagGiftItemList, self.SortBagItemDataGiftItemListFunc)
end

function s_CSM_AGUI_SendGiftUI.SortBagItemDataGiftItemListFunc(A, B)
  if A.bCanSendGift ~= B.bCanSendGift then
    return A.bCanSendGift
  elseif A.bPreferGift ~= B.bPreferGift then
    return A.bPreferGift
  elseif A.AffinityExp ~= B.AffinityExp then
    return A.AffinityExp > B.AffinityExp
  elseif A.Rare ~= B.Rare then
    return A.Rare > B.Rare
  elseif A.item_num ~= B.item_num then
    return A.item_num > B.item_num
  else
    return A.ItemID < B.ItemID
  end
end

function s_CSM_AGUI_SendGiftUI.SortCommonAffinityGiftItemListFunc(A, B)
  if A.bPreferGift ~= B.bPreferGift then
    return A.bPreferGift
  elseif A.AffinityExp ~= B.AffinityExp then
    return A.AffinityExp > B.AffinityExp
  elseif A.Rare ~= B.Rare then
    return A.Rare > B.Rare
  elseif A.ItemCount ~= B.ItemCount then
    return A.ItemCount > B.ItemCount
  else
    return A.ItemID < B.ItemID
  end
end

function s_CSM_AGUI_SendGiftUI:HandleAffinityChangedUINotify(UpdateType, OldLevel, OldExp)
  if not self.CurrentCharacterAffinityData then
    return
  end
  local CurrentAffinityLevel = self.CurrentCharacterAffinityData.Level
  local CurrentAffinityExp = self.CurrentCharacterAffinityData.Exp
  local CurrentCharacterID = self.CurrentCharacterID
  if CurrentAffinityLevel ~= OldLevel or CurrentAffinityExp ~= OldExp then
    local AffinityHUDTipsData = {
      CharacterID = CurrentCharacterID,
      OldLevel = OldLevel,
      OldExp = OldExp,
      NewLevel = CurrentAffinityLevel,
      NewExp = CurrentAffinityExp,
      UpdateType = UpdateType,
      bLevelChanged = OldLevel < CurrentAffinityLevel,
      bTeamTipsStyle = false,
      TeamExpAddition = 0,
      ExpAddition = self.AffinitySystem:CalcAffinityExpAddition(CurrentCharacterID, OldLevel, OldExp, CurrentAffinityLevel, CurrentAffinityExp),
      bMaxLevel = CurrentAffinityLevel >= self.AffinitySystem:GetMaxAffinityLevel()
    }
    self.AffinitySystem:PushAffinityHUDTips(AffinityHUDTipsData)
  end
end

function s_CSM_AGUI_SendGiftUI:TryShowReturnGiftPopup()
  if not self.ReturnGiftItemList or #self.ReturnGiftItemList <= 0 then
    return
  end
  _SP.Logger.LogFormat("s_CSM_AGUI_SendGiftUI:TryShowReturnGiftPopup ReturnGiftItemList.Num :%d", #self.ReturnGiftItemList)
  self.AffinityModule:TrackDataReport_Affinity_GiftReturn({
    fav_character_id = self.CurrentCharacterID,
    trigger_condition = "",
    favorability_level = self.CurrentCharacterAffinityData and self.CurrentCharacterAffinityData.Level or 0
  })
  local DisplayRewardItems = {}
  for _, GiftItem in ipairs(self.ReturnGiftItemList) do
    local ItemID = GiftItem.ItemID
    local ItemCount = GiftItem.ItemCount
    local ItemInfo = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(ItemID)
    if ItemInfo then
      local DisplayRewardItem = {
        id = ItemID,
        num = ItemCount,
        Rare = ItemInfo.Rare
      }
      DisplayRewardItems[#DisplayRewardItems + 1] = DisplayRewardItem
    else
      _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:TryShowReturnGiftPopup cant find ItemInfo ItemID:%d", ItemID)
    end
  end
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if SystemFunctionController and #DisplayRewardItems > 0 then
    SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", DisplayRewardItems, "ObtainItemsUI")
  end
  self.ReturnGiftItemList = {}
end

function s_CSM_AGUI_SendGiftUI:SetCurrentCharacterUniqueID(CharacterUID)
  if self.CurrentCharacterUniqueID == CharacterUID then
    return
  end
  self.CurrentCharacterUniqueID = CharacterUID
  self.AffinityModule:SetSendGiftCharacterUID(CharacterUID)
end

function s_CSM_AGUI_SendGiftUI:OpenGiftGivingUI()
  if self.AffinityModule then
    self.AffinityModule:StopInteractScenario()
  else
    _SP.Logger.LogWarn("[SendGiftUI] s_CSM_AGUI_SendGiftUI:OpenGiftGivingUI AffinityModule is nil")
  end
  self.ViewModel:CloseWidget("UMG_AffinityUI_Dialogue")
  self.ViewModel:OpenWidget("UMG_AffinityUI_GiftGiving_MainUI")
end

function s_CSM_AGUI_SendGiftUI:ReqEnterSendGiftFlow()
  if not self.CurrentCharacterAffinityData then
    _SP.Logger.LogWarn("s_CSM_AGUI_SendGiftUI:ReqEnterSendGiftFlow cant find AffinityData UniqueID:%d", self.CurrentCharacterUniqueID)
    return
  end
  local AssistantPos = self.CurrentCharacterAffinityData.AssistantPos
  if self.AffinityModule:IsValidPosition(AssistantPos) then
    self.bUseTempAssistantNPC = false
  else
    self.bUseTempAssistantNPC = true
  end
end

function s_CSM_AGUI_SendGiftUI:ReqExitSendGiftFlow()
  if self.CurrentCharacterUniqueID and self.CurrentCharacterUniqueID > 0 then
    self.AffinityModule:ReqStopPerformSendGiftResult(self.CurrentCharacterUniqueID)
  end
  self:TryExitSystem()
end

function s_CSM_AGUI_SendGiftUI:IsBreakTaskFinished(BreakTaskID)
  return self.AffinitySystem:IsBreakTaskFinished(BreakTaskID)
end

function s_CSM_AGUI_SendGiftUI:GetCurrentUIAffinityProgressData()
  if self.CurrentUIAffinityProgressData then
    return _SP.DeepCopyTable(self.CurrentUIAffinityProgressData, {})
  end
  return nil
end

function s_CSM_AGUI_SendGiftUI:GetCurrentCharacterID()
  return self.CurrentCharacterID
end

function s_CSM_AGUI_SendGiftUI:GetPreferGiftsData()
  if self.PreferGiftsData then
    return _SP.DeepCopyTable(self.PreferGiftsData, {})
  end
  return nil
end

function s_CSM_AGUI_SendGiftUI:GetCharacterMaxSendGiftTimes()
  return self.CharacterMaxSendGiftTimes
end

function s_CSM_AGUI_SendGiftUI:GetCharacterRemainingSendGiftTimes()
  return self.CharacterRemainingGiftTimes
end

function s_CSM_AGUI_SendGiftUI:GetCharacterRemainingExtraGiftTimes()
  return self.CharacterRemainingExtraGiftTimes
end

function s_CSM_AGUI_SendGiftUI:GetRemainingGiftTimes()
  return self.RemainingGiftTimes
end

function s_CSM_AGUI_SendGiftUI:GetEffectiveRemainingGiftTimes()
  return self.EffectiveRemainingGiftTimes or 0
end

function s_CSM_AGUI_SendGiftUI:GetBagGiftItemList()
  return _SP.DeepCopyTable(self.BagGiftItemList, {})
end

function s_CSM_AGUI_SendGiftUI:ReqSendGift(GiftItemList)
  if self.AffinityModule then
    self.AffinityModule:ReqSendGift(self.CurrentCharacterUniqueID, GiftItemList)
  else
    _SP.Logger.LogError("s_CSM_AGUI_SendGiftUI:ReqSendGift AffinityModule is nil!")
  end
end

function s_CSM_AGUI_SendGiftUI:RegisterOnAffinityGiftUISystemDataChanged(luaObject, callback, ...)
  return self.OnAffinityGiftUISystemDataChanged:Register(luaObject, callback, ...)
end

function s_CSM_AGUI_SendGiftUI:UnRegisterOnAffinityGiftUISystemDataChanged(bindID)
  self.OnAffinityGiftUISystemDataChanged:UnRegister(bindID)
end

function s_CSM_AGUI_SendGiftUI:GetBoolPlayingHideUI()
  return self.BoolPlayingHideUI
end

function s_CSM_AGUI_SendGiftUI:OnRequestTrackBreakTask()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  local TaskModule = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  if not TaskModule then
    _SP.Logger.LogError("s_CSM_AGUI_SendGiftUI:OnRequestTrackBreakTask, TaskModule is nil")
    return
  end
  local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
  if not TaskInfoSystem then
    _SP.Logger.LogError("s_CSM_AGUI_SendGiftUI:OnRequestTrackBreakTask, TaskInfoSystem is nil")
    return
  end
  local taskUICfg = TaskInfoSystem:GetTargetTaskUIConfig(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, self.CurrentCharacterAffinityData.BreakTaskID)
  if not taskUICfg then
    _SP.Logger.LogError("s_CSM_AGUI_SendGiftUI:OnRequestTrackBreakTask, taskUICfg is nil")
    return
  end
  local Args = {}
  Args.title = _SP.MultiLanguageManager:GetLanguageTransData(1951000027)
  Args.content = string.gsub(_SP.MultiLanguageManager:GetLanguageTransData(1951000107), "{0}", _SP.MultiLanguageManager:GetLanguageTransData(taskUICfg.task_name))
  Args.luaObject = self
  
  function Args.cancelCallBack()
  end
  
  Args.confirmCallBack = self.OnSureTrackBreakTask
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  PopupSystem:OnOpenDialog(Args)
end

function s_CSM_AGUI_SendGiftUI:OnSureTrackBreakTask()
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  if TaskNavModule then
    TaskNavModule:SetCurTrackTask(self.CurrentCharacterAffinityData.BreakTaskID)
  end
  self:ReqExitSendGiftFlow()
end

function s_CSM_AGUI_SendGiftUI:_GetCharacterCameraTransform(bUsePerformPos)
  local GMPos = bUsePerformPos and self.GMPerformCameraPosition or self.GMCameraPosition
  local GMRot = bUsePerformPos and self.GMPerformCameraRotation or self.GMCameraRotation
  if GMPos and GMRot then
    return _SP.TypeConversion.NewTransform(GMPos, GMRot)
  end
  local ConfigPos, ConfigRot
  if self.CurrentCharacterID and self.CurrentCharacterID > 0 then
    local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, self.CurrentCharacterID)
    if ConfigRow then
      ConfigPos = bUsePerformPos and ConfigRow.PerformCamPos or ConfigRow.NormalCamPos
      ConfigRot = bUsePerformPos and ConfigRow.PerformCamRot or ConfigRow.NormalCamRot
    end
  end
  local DefaultPos = bUsePerformPos and self.PerformCameraPosition or self.CameraPosition
  local DefaultRot = bUsePerformPos and self.PerformCameraRotation or self.CameraRotation
  local FinalPos = GMPos or ConfigPos or DefaultPos
  local FinalRot = GMRot or ConfigRot or DefaultRot
  return _SP.TypeConversion.NewTransform(FinalPos, FinalRot)
end

function s_CSM_AGUI_SendGiftUI:DeactivateAnimCamera()
  _SP.Logger.LogFormat("[AffinityGiftUI] s_CSM_AGUI_SendGiftUI:DeactivateAnimCamera self.AnimCameraID:%s", tostring(self.AnimCameraID))
  if self.AnimCameraID then
    _SP.CameraSystem:DeactivateAnimCamera(self.AnimCameraID)
    self.AnimCameraID = nil
  end
end

function s_CSM_AGUI_SendGiftUI:ShowCurrentCharacter()
  _SP.Logger.LogFormat("[AffinityGiftUI] s_CSM_AGUI_SendGiftUI:ShowCurrentCharacter Start bHideCurrentCharacter:%s", tostring(self.bHideCurrentCharacter))
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManagerModule and self.bHideCurrentCharacter then
    self.bHideCurrentCharacter = false
    _SP.Logger.LogFormat("[AffinityGiftUI] s_CSM_AGUI_SendGiftUI:ShowCurrentCharacter bHideCurrentCharacter is true, ShowCurrentCharacter")
    RoleManagerModule:ShowCurrentCharacter()
  end
end

function s_CSM_AGUI_SendGiftUI:GMSetDefaultCameraPosition(Position)
  self.GMCameraPosition = Position
  _SP.Logger.Log("s_CSM_AGUI_SendGiftUI:GMSetDefaultCameraPosition Position: (%.2f, %.2f, %.2f)", Position.x, Position.y, Position.z)
  local ToastMessage = string.format("CameraPosition: (%.2f, %.2f, %.2f)", Position.x, Position.y, Position.z)
  _SP.UIManager:ShowToastWidget(ToastMessage)
  if self.NPCInstanceID and self.NPCInstanceID > 0 then
    self:StartCameraIn(self.NPCInstanceID, false)
  end
end

function s_CSM_AGUI_SendGiftUI:GMSetDefaultCameraRotation(Rotation)
  self.GMCameraRotation = Rotation
  _SP.Logger.Log("s_CSM_AGUI_SendGiftUI:GMSetDefaultCameraRotation Rotation: (%.2f, %.2f, %.2f)", Rotation.pitch, Rotation.roll, Rotation.yaw)
  local ToastMessage = string.format("CameraRotation: (%.2f, %.2f, %.2f)", Rotation.pitch, Rotation.roll, Rotation.yaw)
  _SP.UIManager:ShowToastWidget(ToastMessage)
  if self.NPCInstanceID and self.NPCInstanceID > 0 then
    self:StartCameraIn(self.NPCInstanceID, false)
  end
end

function s_CSM_AGUI_SendGiftUI:GMSetPerformCameraPosition(Position)
  self.GMPerformCameraPosition = Position
  _SP.Logger.Log("s_CSM_AGUI_SendGiftUI:GMSetPerformCameraPosition Position: (%.2f, %.2f, %.2f)", Position.x, Position.y, Position.z)
  local ToastMessage = string.format("PerformCameraPosition: (%.2f, %.2f, %.2f)", Position.x, Position.y, Position.z)
  _SP.UIManager:ShowToastWidget(ToastMessage)
end

function s_CSM_AGUI_SendGiftUI:GMSetPerformCameraRotation(Rotation)
  self.GMPerformCameraRotation = Rotation
  _SP.Logger.Log("s_CSM_AGUI_SendGiftUI:GMSetPerformCameraRotation Rotation: (%.2f, %.2f, %.2f)", Rotation.pitch, Rotation.roll, Rotation.yaw)
  local ToastMessage = string.format("PerformCameraRotation: (%.2f, %.2f, %.2f)", Rotation.pitch, Rotation.roll, Rotation.yaw)
  _SP.UIManager:ShowToastWidget(ToastMessage)
end

function s_CSM_AGUI_SendGiftUI:GMStartPerform(bHasPreferGift, bHasReturnGift)
  bHasPreferGift = bHasPreferGift or false
  bHasReturnGift = bHasReturnGift or false
  if self.CurrentCharacterUniqueID then
    self.AffinityModule:ReqStartPerformSendGiftResult(self.CurrentCharacterUniqueID, bHasPreferGift, bHasReturnGift)
  end
end

return s_CSM_AGUI_SendGiftUI

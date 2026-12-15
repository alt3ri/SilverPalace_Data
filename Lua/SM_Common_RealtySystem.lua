local SM_Common_RealtySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
local ConstructBlackTransitionTag = "RealtySystem:ConstructBlack"
local ConstructLoadingTransitionTag = "RealtySystem:ConstructLoading"
local BigMapSwitchingGroup = "BigMapPanel"
local IntelDispatchGroup = "IntelligenceCenterDispatchUI"
local ConstructTransitionCloseMode = {EnterCameraTransitionReady = 1, DetailCameraFinished = 2}
SM_Common_RealtySystem.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_RealtySystem/SMC_Common_RealtySystem"):New()
SM_Common_RealtySystem.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_RealtySystem/SL_Common_RealtySystem"):New()

function SM_Common_RealtySystem:OnInitialize(MainModuleConfig)
  self._cameraFlowSerial = 0
  self._realtyGroundSessionSwitcherHandle = nil
  self._realtyGroundSessionWastedBindID = nil
  self._bEndPlayerGroundSessionAfterMainDeActive = nil
  self._pendingDetailHouseID = nil
  self._pendingDetailFinishBindID = nil
  self._pendingDetailSwitcherHandle = nil
  self._detailEntryZoneID = nil
  self.MainHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.RealtySystem)
  if self.MainHandle then
    self.MainHandle:RegisterOnSystemFunctionActive(self, self.OnRealtySystemActive)
    self.MainHandle:RegisterOnSystemFunctionDeActive(self, self.OnRealtySystemDeActive)
  end
  self.DetailHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.RealtySystemDetailUI)
  if self.DetailHandle then
    self.DetailHandle:RegisterOnSystemFunctionActive(self, self.OnRealtySystemDetailActive)
    self.DetailHandle:RegisterOnSystemFunctionDeActive(self, self.OnRealtySystemDetailDeActive)
  end
  self.LevelUpRewardHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.RealtyLevelUpRewardUI)
  if self.LevelUpRewardHandle then
    self.LevelUpRewardHandle:RegisterOnSystemFunctionActive(self, self.OnRealtyLevelUpRewardUIActive)
    self.LevelUpRewardHandle:RegisterOnSystemFunctionDeActive(self, self.OnRealtyLevelUpRewardUIDeActive)
  end
  self.RealtyPatrolSystem = self:GetSubModuleSystem("RealtyPatrol")
  if not self.RealtyPatrolSystem then
    _SP.Logger.LogError("SM_Common_RealtySystem:OnInitialize RealtyPatrolSystem is nil!")
    return
  end
  self.PatrolOverviewSystem = self:GetSubModuleSystem("PatrolOverview")
  if not self.PatrolOverviewSystem then
    _SP.Logger.LogError("SM_Common_RealtySystem:OnInitialize PatrolOverviewSystem is nil!")
    return
  end
  self.HouseModule = self:GetOtherSubModule("House")
  if not self.HouseModule then
    _SP.Logger.LogError("SM_Common_RealtySystem:OnInitialize HouseModule is nil!")
    return
  end
end

function SM_Common_RealtySystem:OnUnInitialize()
  self:_SetWorldFunctionsDisabled(false)
  self:_ClearPendingDetailJump()
  self._detailEntryZoneID = nil
  local bConfirmedExit = self._bEndPlayerGroundSessionAfterMainDeActive == true
  local bWaitingExitCamera = bConfirmedExit and nil ~= self._deActiveCallbackHandle
  if bConfirmedExit and not bWaitingExitCamera then
    self:_EndPlayerGroundStreamingSession("RealtyOwnerUnInitializeConfirmedExit")
  else
    self:_UnBindRealtyGroundSessionSwitcher()
    if not bWaitingExitCamera then
      self._bEndPlayerGroundSessionAfterMainDeActive = nil
    end
  end
  if self.MainHandle then
    self.MainHandle:UnRegisterOnSystemFunctionActive()
    self.MainHandle:UnRegisterOnSystemFunctionDeActive()
  end
  if self.DetailHandle then
    self.DetailHandle:UnRegisterOnSystemFunctionActive()
    self.DetailHandle:UnRegisterOnSystemFunctionDeActive()
  end
  if self.LevelUpRewardHandle then
    self.LevelUpRewardHandle:UnRegisterOnSystemFunctionActive()
    self.LevelUpRewardHandle:UnRegisterOnSystemFunctionDeActive()
  end
  self:MarkNextMainDeActiveSkipCameraReset(false)
  self:MarkNextDetailDeActiveSkipCameraReset(false)
  self:EndConstructTransition("OnUnInitialize")
end

function SM_Common_RealtySystem:_ClearPendingDetailJump()
  local SwitcherHandle = self._pendingDetailSwitcherHandle
  if SwitcherHandle and self._pendingDetailFinishBindID then
    SwitcherHandle:UnRegisterSwitchFinish(self._pendingDetailFinishBindID)
  end
  self._pendingDetailHouseID = nil
  self._pendingDetailFinishBindID = nil
  self._pendingDetailSwitcherHandle = nil
end

function SM_Common_RealtySystem:_UnBindRealtyGroundSessionSwitcher()
  if self._realtyGroundSessionSwitcherHandle and self._realtyGroundSessionWastedBindID then
    self._realtyGroundSessionSwitcherHandle:UnRegisterSwitchWasted(self._realtyGroundSessionWastedBindID)
  end
  self._realtyGroundSessionSwitcherHandle = nil
  self._realtyGroundSessionWastedBindID = nil
end

function SM_Common_RealtySystem:_BindRealtyGroundSessionSwitcher(SwitcherHandle)
  if self._realtyGroundSessionSwitcherHandle == SwitcherHandle and self._realtyGroundSessionWastedBindID then
    return
  end
  self:_UnBindRealtyGroundSessionSwitcher()
  if not SwitcherHandle then
    return
  end
  self._realtyGroundSessionSwitcherHandle = SwitcherHandle
  self._realtyGroundSessionWastedBindID = SwitcherHandle:RegisterSwitchWasted(self, self._OnRealtyGroundSessionSwitchWasted)
end

function SM_Common_RealtySystem:_OnRealtyGroundSessionSwitchWasted(Context)
  local SwitcherHandle = self._realtyGroundSessionSwitcherHandle
  if not SwitcherHandle or Context ~= SwitcherHandle.Context then
    return
  end
  self:_EndPlayerGroundStreamingSession("RealtyMainSwitchWasted")
end

function SM_Common_RealtySystem:_EndPlayerGroundStreamingSession(Reason)
  self._bEndPlayerGroundSessionAfterMainDeActive = nil
  self:_UnBindRealtyGroundSessionSwitcher()
  local HouseModule = self:GetOtherSubModule("House")
  if HouseModule then
    HouseModule:EndRealtySession(Reason)
  end
end

function SM_Common_RealtySystem:_TryEndPlayerGroundStreamingSessionAfterMainDeActive(Reason)
  if not self._bEndPlayerGroundSessionAfterMainDeActive then
    return
  end
  self:_EndPlayerGroundStreamingSession(Reason)
end

function SM_Common_RealtySystem:OnSystemFunctionConstruct(Params, WaitingList)
  if self._constructTransitionID then
    self:EndConstructTransition("ConstructReEnter")
  end
  self._constructTransitionCloseMode = nil
  if not self:_IsRealtySystemJumpingBack(Params) then
    self._constructTransitionID = _SP.UIManager:StartTransition(1, 0, ConstructBlackTransitionTag)
    self._constructTransitionTag = ConstructBlackTransitionTag
    self._constructTransitionCloseMode = ConstructTransitionCloseMode.EnterCameraTransitionReady
  elseif self:_GetSwitchingSourceGroup(Params) == BigMapSwitchingGroup then
    local HouseModule = self:GetOtherSubModule("House")
    local HouseConfig = HouseModule and HouseModule.SubModuleConfig or nil
    local StyleID = HouseConfig and HouseConfig.EnterTransitionID or 2
    local Duration = HouseConfig and HouseConfig.EnterBlendTime or nil
    self._constructTransitionID = _SP.UIManager:StartTransition(StyleID, Duration, ConstructLoadingTransitionTag)
    self._constructTransitionTag = ConstructLoadingTransitionTag
    self._constructTransitionCloseMode = ConstructTransitionCloseMode.DetailCameraFinished
  end
end

function SM_Common_RealtySystem:EndConstructTransition(Reason)
  if self._constructTransitionID then
    _SP.UIManager:EndTransition(self._constructTransitionID, nil, self._constructTransitionTag or ConstructBlackTransitionTag)
    self._constructTransitionID = nil
  end
  self._constructTransitionTag = nil
  self._constructTransitionCloseMode = nil
  self._constructCameraTransitionID = nil
end

function SM_Common_RealtySystem:OnConstructCameraTransitionReady()
  if self._constructCameraTransitionID then
    self._constructCameraTransitionID = nil
    self:EndConstructTransition("CameraTransitionReady")
  end
end

function SM_Common_RealtySystem:_IsRealtySystemJumpingBack(Params)
  local SwitcherHandle = Params and Params.SwitcherHandle or nil
  if SwitcherHandle and SwitcherHandle.IsJumpingBack then
    return SwitcherHandle:IsJumpingBack()
  end
  return _SP.SystemFunctionController:IsGroupJumpingBack("RealtySystem")
end

function SM_Common_RealtySystem:_GetSwitchingSourceGroup(Params)
  local AnotherGroup
  local SwitcherHandle = Params and Params.SwitcherHandle or nil
  if SwitcherHandle and SwitcherHandle.GetAnotherSwitchingGroup then
    AnotherGroup = SwitcherHandle:GetAnotherSwitchingGroup()
    return AnotherGroup
  end
  AnotherGroup = _SP.SystemFunctionController:GetAnotherSwitchingGroup("RealtySystem")
  return AnotherGroup
end

function SM_Common_RealtySystem:_ShouldSkipEnterCameraLoad(Params)
  local bJumpingBack = self:_IsRealtySystemJumpingBack(Params)
  local bDetailSkipMarked = self._bSkipNextDetailDeActiveCameraReset == true
  return bJumpingBack and bDetailSkipMarked
end

function SM_Common_RealtySystem:_SetWorldFunctionsDisabled(bDisable)
  if self.bWorldFunctionsDisabled == true == bDisable then
    return
  end
  local SystemStateObserverModule = self:GetOtherSubModule("SystemStateObserver")
  if not SystemStateObserverModule then
    return
  end
  self.bWorldFunctionsDisabled = bDisable
  SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.ConversationNPC, bDisable, "SM_Common_RealtySystem")
  SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCFlow, bDisable, "SM_Common_RealtySystem")
  SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCMonster, bDisable, "SM_Common_RealtySystem")
  SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.DTypeScenario, bDisable, "SM_Common_RealtySystem")
  SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Billboard, bDisable, "SM_Common_RealtySystem")
end

function SM_Common_RealtySystem:CloseCameraAndResetObserver(DeActiveCallback)
  local HouseModule = self:GetOtherSubModule("House")
  if HouseModule then
    HouseModule:StartTransitionLogic()
    if DeActiveCallback then
      self._deActiveCallbackHandle = HouseModule:RegisterCameraMoveFinishedDelegate(self, DeActiveCallback)
    end
    HouseModule:MoveCameraWhenExitHouseSystem()
  elseif DeActiveCallback then
    DeActiveCallback(self)
  end
  self:_SetWorldFunctionsDisabled(false)
end

function SM_Common_RealtySystem:OnDeActiveFinishCallback()
  local HouseModule = self:GetOtherSubModule("House")
  if HouseModule and self._deActiveCallbackHandle then
    HouseModule:UnRegisterCameraMoveFinishedDelegate(self._deActiveCallbackHandle)
    self._deActiveCallbackHandle = nil
  end
  if self.MainHandle then
    self.MainHandle:OnSystemFunctionDeActiveFinish()
  end
  self:_TryEndPlayerGroundStreamingSessionAfterMainDeActive("RealtyMainLastDeActive")
end

function SM_Common_RealtySystem:OnExitToCriticalGroupCallback()
  local HouseModule = self:GetOtherSubModule("House")
  if HouseModule and self._deActiveCallbackHandle then
    HouseModule:UnRegisterCameraMoveFinishedDelegate(self._deActiveCallbackHandle)
    self._deActiveCallbackHandle = nil
  end
  if self.DetailSwitchHandle then
    self.DetailSwitchHandle:OnSystemExitToCriticalGroup()
    self.DetailSwitchHandle = nil
  else
    self:MarkNextMainDeActiveSkipCameraReset(false)
    self:MarkNextDetailDeActiveSkipCameraReset(false)
  end
end

function SM_Common_RealtySystem:OnDetailDeActiveFinishCallback()
  local HouseModule = self:GetOtherSubModule("House")
  if HouseModule and self._deActiveCallbackHandle then
    HouseModule:UnRegisterCameraMoveFinishedDelegate(self._deActiveCallbackHandle)
    self._deActiveCallbackHandle = nil
  end
  if self.DetailHandle then
    self.DetailHandle:OnSystemFunctionDeActiveFinish()
  end
end

function SM_Common_RealtySystem:OnRealtySystemActive(Params)
  local NewRealtySwitchHandle = Params and Params.SwitcherHandle or nil
  self:_ClearPendingDetailJump()
  self.RealtySwitchHandle = NewRealtySwitchHandle
  local ActiveParams = Params and Params.ActiveParams and Params.ActiveParams.RealtySystem or {}
  local bReturningFromDetail = self._exitFormDetail == true
  local bJumpingBack = self:_IsRealtySystemJumpingBack(Params)
  local HouseModule = self:GetOtherSubModule("House")
  self._bEndPlayerGroundSessionAfterMainDeActive = nil
  self:_BindRealtyGroundSessionSwitcher(self.RealtySwitchHandle)
  if HouseModule then
    HouseModule:BeginRealtySession()
  end
  local RealtyMainUI = self:GetSubModuleSystem("RealtyMainUI")
  local TargetZoneID
  if bReturningFromDetail then
    TargetZoneID = self._exitFormDetailTargetZoneID
    if TargetZoneID and RealtyMainUI and not RealtyMainUI:GetHouseZoneData(TargetZoneID) then
      _SP.Logger.LogWarn("SM_Common_RealtySystem:OnRealtySystemActive \232\175\166\230\131\133\232\191\148\229\155\158 ZoneID \230\151\160\230\149\136\239\188\140\233\153\141\231\186\167\228\189\191\231\148\168\232\191\155\229\133\165\229\143\130\230\149\176 ZoneID=%s", tostring(TargetZoneID))
      TargetZoneID = nil
    end
  end
  TargetZoneID = TargetZoneID or ActiveParams.TargetZoneID
  if not TargetZoneID and ActiveParams.TargetHouseID and HouseModule then
    local TargetBlockInfo = HouseModule:GetBlockInfoByHouseID(ActiveParams.TargetHouseID)
    if TargetBlockInfo then
      TargetZoneID = TargetBlockInfo.ZoneID
    else
      _SP.Logger.LogWarn("SM_Common_RealtySystem:OnRealtySystemActive \229\137\141\229\190\128\230\136\191\228\186\167\229\143\141\230\159\165 Zone \229\164\177\232\180\165 HouseID=%s", tostring(ActiveParams.TargetHouseID))
    end
  end
  if not TargetZoneID and HouseModule then
    TargetZoneID = HouseModule:GetDefaultOpenZoneIDAndMapID() or HouseModule:GetCurrentZoneIDAndMapID()
  end
  local bSkipEnterCameraLoad = self:_ShouldSkipEnterCameraLoad(Params)
  if HouseModule then
    if not bReturningFromDetail then
      self:TrackDataReport_House_Enter()
      if not bSkipEnterCameraLoad then
        HouseModule:MoveCameraWhenEnterHouseSystem(TargetZoneID)
        if self._constructTransitionCloseMode == ConstructTransitionCloseMode.EnterCameraTransitionReady and self._constructTransitionID and HouseModule.GetActiveCameraTransitionID then
          self._constructCameraTransitionID = HouseModule:GetActiveCameraTransitionID()
          if self._constructCameraTransitionID then
            _SP.UIManager:SetTransitionDelegate(self._constructCameraTransitionID, self, self.OnConstructCameraTransitionReady, nil)
          end
        end
      end
    else
      local MainController = self.ViewModel:GetWidgetLuaObject("UMG_RealtySystem_Main")
      if MainController and MainController.WidgetBP and MainController.WidgetBP:IsValid() then
        MainController:PrepareDetailReturnEntrance(TargetZoneID)
      end
      HouseModule:MoveCameraFromHouseToZone(nil, TargetZoneID)
      if MainController and MainController.WidgetBP and MainController.WidgetBP:IsValid() then
        MainController:EndDetailReturnCameraStartScope()
      end
    end
  end
  if bReturningFromDetail then
    self._detailEntryZoneID = nil
    self._exitFormDetail = nil
    self._exitFormDetailTargetZoneID = nil
  end
  if self._constructTransitionCloseMode == ConstructTransitionCloseMode.EnterCameraTransitionReady and not self._constructCameraTransitionID then
    self._constructTransitionCloseMode = nil
  end
  if RealtyMainUI then
    local TargetAreaIndex = RealtyMainUI:GetAreaIndexByZoneID(TargetZoneID)
    RealtyMainUI:SyncCurrentZoneState(TargetZoneID, TargetAreaIndex, nil, ActiveParams)
  end
  self:OpenWidget("UMG_RealtySystem_Main")
  self:BackFromAnotherGroup(Params)
  if self._constructTransitionID and self._constructTransitionCloseMode ~= ConstructTransitionCloseMode.EnterCameraTransitionReady then
    self:EndConstructTransition("MainActive")
  end
  if self.MainHandle then
    self.MainHandle:OnSystemFunctionActiveFinish()
  end
  self:_SetWorldFunctionsDisabled(true)
  if not bReturningFromDetail and ActiveParams.TargetHouseID and self.RealtySwitchHandle then
    self._pendingDetailHouseID = ActiveParams.TargetHouseID
    self._pendingDetailSwitcherHandle = self.RealtySwitchHandle
    self._pendingDetailFinishBindID = self.RealtySwitchHandle:RegisterSwitchFinish(self, self._OnRealtySystemSwitchFinish)
  end
end

function SM_Common_RealtySystem:_OnRealtySystemSwitchFinish(GroupFrom, GroupTo, Result)
  local TargetHouseID = self._pendingDetailHouseID
  self:_ClearPendingDetailJump()
  if TargetHouseID then
    self:OpenHouseDetailByHouseID(TargetHouseID)
  end
end

function SM_Common_RealtySystem:OnRealtySystemDeActive()
  for _, WidgetInfo in pairs(self.SubModuleConfig.WidgetPanelList) do
    if WidgetInfo.WidgetName then
      self:CloseWidget(WidgetInfo.WidgetName)
    end
  end
  local bGroupDeactivating = _SP.SystemFunctionController:IsGroupDeActivating("RealtySystem")
  local bLastDeActivating = _SP.SystemFunctionController:IsGroupLastDeActivating("RealtySystem")
  if bLastDeActivating then
    self._bEndPlayerGroundSessionAfterMainDeActive = true
  end
  local bSkipCameraReset = self:_ShouldSkipMainDeActiveCameraReset()
  if bSkipCameraReset then
    if self.MainHandle then
      self.MainHandle:OnSystemFunctionDeActiveFinish()
    end
    self:_TryEndPlayerGroundStreamingSessionAfterMainDeActive("RealtyMainLastDeActive")
    return
  end
  self:CloseCameraAndResetObserver(self.OnDeActiveFinishCallback)
end

function SM_Common_RealtySystem:MarkNextMainDeActiveSkipCameraReset(bSkip)
  self._bSkipNextMainDeActiveCameraReset = false ~= bSkip and true or nil
end

function SM_Common_RealtySystem:_ConsumeNextMainDeActiveSkipCameraReset()
  if self._bSkipNextMainDeActiveCameraReset then
    self._bSkipNextMainDeActiveCameraReset = nil
    return true
  end
  return false
end

function SM_Common_RealtySystem:_ShouldSkipMainDeActiveCameraReset()
  if self:_ConsumeNextMainDeActiveSkipCameraReset() then
    return true
  end
  local bGroupDeactivating = _SP.SystemFunctionController:IsGroupDeActivating("RealtySystem")
  local SwitcherHandle = self.RealtySwitchHandle
  local AnotherGroup = SwitcherHandle and SwitcherHandle.GetAnotherSwitchingGroup and SwitcherHandle:GetAnotherSwitchingGroup() or nil
  if bGroupDeactivating then
    local InternalTargetGroup = {
      RealtySystem = true,
      RealtySystemDetailUI = true,
      RealtyLevelUpRewardUI = true,
      IntelligenceCenterDispatchUI = true
    }
    if InternalTargetGroup[AnotherGroup] then
      return true
    end
    return false
  end
  return true
end

function SM_Common_RealtySystem:ExitMain()
  if self.RealtySwitchHandle then
    self:_ClearPendingDetailJump()
    self:TrackDataReport_House_Leave()
    self.RealtySwitchHandle:OnSystemExit()
    self.RealtySwitchHandle = nil
  end
end

function SM_Common_RealtySystem:OnRealtySystemDetailActive(Params)
  self.DetailSwitchHandle = Params.SwitcherHandle
  local ZoneID = Params.ActiveParams.RealtySystemDetailUI.ZoneID
  local BlockID = Params.ActiveParams.RealtySystemDetailUI.BlockID
  local IsJump = Params.ActiveParams.RealtySystemDetailUI.IsJump
  self._detailEntryZoneID = ZoneID
  local ViewModel = self:GetViewModel()
  local Detail_Lua = ViewModel:GetWidgetLuaObject("UMG_RealtySystem_DetailsScreen")
  Detail_Lua:SetCurrentZoneAndBlockID(ZoneID, BlockID, IsJump)
  self:_RequestInteriorHouseData(BlockID)
  self:OpenWidget("UMG_RealtySystem_DetailsScreen")
  if self._constructTransitionID and self._constructTransitionCloseMode ~= ConstructTransitionCloseMode.DetailCameraFinished then
    self:EndConstructTransition("DetailActive")
  end
  self.DetailHandle:OnSystemFunctionActiveFinish()
end

function SM_Common_RealtySystem:OnRealtySystemDetailDeActive()
  self:CloseWidget("UMG_RealtySystem_DetailsScreen")
  self._detailEntryZoneID = nil
  local bDetailSkipConsumed = self:_ConsumeNextDetailDeActiveSkipCameraReset()
  local bExitFromDetail = self._exitFormDetail == true
  local AnotherGroup = self.DetailSwitchHandle and self.DetailSwitchHandle.GetAnotherSwitchingGroup and self.DetailSwitchHandle:GetAnotherSwitchingGroup() or nil
  local bKeepCameraForButler = "HomesteadButlerUI" == AnotherGroup or "HomesteadButlerSkillUI" == AnotherGroup
  local bSkipCameraReset = bDetailSkipConsumed or bExitFromDetail or bKeepCameraForButler
  if bKeepCameraForButler then
    self._cameraFlowSerial = self._cameraFlowSerial + 1
    _SP.Logger.Log("[RealtyCameraFlow] OpID=", self._cameraFlowSerial, " Op=DetailToButler Target=", AnotherGroup, " Policy=KeepCamera Reason=InternalGroup Result=Kept")
  end
  if bSkipCameraReset then
    if self.DetailHandle then
      self.DetailHandle:OnSystemFunctionDeActiveFinish()
    end
    return
  end
  self:CloseCameraAndResetObserver(self.OnDetailDeActiveFinishCallback)
end

function SM_Common_RealtySystem:MarkNextDetailDeActiveSkipCameraReset(bSkip)
  self._bSkipNextDetailDeActiveCameraReset = false ~= bSkip and true or nil
end

function SM_Common_RealtySystem:_ConsumeNextDetailDeActiveSkipCameraReset()
  if self._bSkipNextDetailDeActiveCameraReset then
    self._bSkipNextDetailDeActiveCameraReset = nil
    return true
  end
  return false
end

function SM_Common_RealtySystem:_RequestInteriorHouseData(BlockID)
  local BlockData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseBlock, BlockID)
  local HouseGroup = BlockData and BlockData.HouseGroup or {}
  local HomesteadButlerModule = self:GetOtherSubModule("HomesteadButler")
  if HomesteadButlerModule and HouseGroup[1] then
    HomesteadButlerModule:RequestHouseButlerInfo(HouseGroup[1])
  end
end

function SM_Common_RealtySystem:BackFromAnotherGroup(Params)
  local SourceGroup = self:_GetSwitchingSourceGroup(Params)
  if SourceGroup == IntelDispatchGroup then
    local ListScreen_Lua = self.ViewModel:GetWidgetLuaObject("UMG_RealtySystem_ListScreen")
    if ListScreen_Lua then
      ListScreen_Lua.CurrentDispatchTabIndex = self.SubModuleConfig.EDispatchTabType.IntelZone
    end
    self:OpenPatrolOverviewUI()
  end
end

function SM_Common_RealtySystem:ExitDetail(TargetZoneID)
  self._exitFormDetail = true
  self._exitFormDetailTargetZoneID = self._detailEntryZoneID or TargetZoneID
  self._detailEntryZoneID = nil
  self:MarkNextDetailDeActiveSkipCameraReset()
  if self.DetailSwitchHandle then
    self.DetailSwitchHandle:OnSystemExit()
    self.DetailSwitchHandle = nil
  end
end

function SM_Common_RealtySystem:ExitBothMainAndDetail()
  self._detailEntryZoneID = nil
  if not self.DetailSwitchHandle then
    self:MarkNextMainDeActiveSkipCameraReset(false)
    self:MarkNextDetailDeActiveSkipCameraReset(false)
    _SP.Logger.LogWarn("SM_Common_RealtySystem:ExitBothMainAndDetail DetailSwitchHandle is nil")
    return
  end
  self:_ClearPendingDetailJump()
  self:TrackDataReport_House_Leave()
  self._exitFormDetail = nil
  self._exitFormDetailTargetZoneID = nil
  self:MarkNextMainDeActiveSkipCameraReset()
  self:MarkNextDetailDeActiveSkipCameraReset()
  self:CloseCameraAndResetObserver(self.OnExitToCriticalGroupCallback)
end

function SM_Common_RealtySystem:OpenCharacterListView(HouseID, bReturnPatrolOverviewOnClose)
  self.RealtyPatrolSystem:OpenCharacterListView(HouseID, bReturnPatrolOverviewOnClose)
end

function SM_Common_RealtySystem:GetSkillIDItemListByHouseID(HouseID)
  local RoleInstIDList = self.HouseModule:GetDispatchInfoConst(HouseID).DispatchedCharacterList or {}
  local SkillItemTable = {}
  local HouseEffectValue = _SP.DataManager.DataEnumTypeConfig.HouseEffectValue
  for _, RoleInstID in pairs(RoleInstIDList) do
    local GlobalEffectList = self.HouseModule:GetCharacterGlobalEffectListByInstID(RoleInstID, HouseID)
    for _, SkillInfo in pairs(GlobalEffectList) do
      if SkillInfo.EffectTargetType == HouseEffectValue.Reward and SkillInfo.IsActive then
        for _, RewardItem in pairs(SkillInfo.EffectValue or {}) do
          if type(RewardItem) == "table" and RewardItem.ItemID then
            table.insert(SkillItemTable, {
              ItemID = RewardItem.ItemID,
              Count = RewardItem.Count
            })
          elseif type(RewardItem) == "string" then
            local itemIDStr, countStr = string.match(RewardItem, "^(%d+)=(%d+)$")
            if itemIDStr then
              table.insert(SkillItemTable, {
                ItemID = tonumber(itemIDStr),
                Count = tonumber(countStr)
              })
            end
          end
        end
      end
    end
  end
  return SkillItemTable
end

function SM_Common_RealtySystem:GetRewardItemListByHouseID(HouseID)
  local Rewarditems = {}
  local HouseDispatch = self:GetHouseDispatchByHouseID(HouseID) or {}
  local DispatchItem = HouseDispatch.DispatchItem or {}
  for _, Item in pairs(DispatchItem) do
    Item.IsExtra = false
    table.insert(Rewarditems, Item)
  end
  local DispatchAttribute = HouseDispatch.DispatchAttribute or {}
  for _, Item in pairs(DispatchAttribute) do
    Item.IsExtra = false
    table.insert(Rewarditems, Item)
  end
  local RoleInstIDList = self.HouseModule:GetDispatchInfoConst(HouseID).DispatchedCharacterList or {}
  local HouseEffectValue = _SP.DataManager.DataEnumTypeConfig.HouseEffectValue
  for _, RoleInstID in pairs(RoleInstIDList) do
    local GlobalEffectList = self.HouseModule:GetCharacterGlobalEffectListByInstID(RoleInstID, HouseID)
    for _, SkillInfo in pairs(GlobalEffectList) do
      if SkillInfo.IsActive then
        local IsExtra = SkillInfo.EffectTargetType == HouseEffectValue.Reward
        if SkillInfo.EffectTargetType == HouseEffectValue.Reward then
          for _, RewardItem in pairs(SkillInfo.EffectValue or {}) do
            if "table" == type(RewardItem) and RewardItem.ItemID then
              table.insert(Rewarditems, {
                ItemID = RewardItem.ItemID,
                Count = RewardItem.Count,
                IsExtra = IsExtra
              })
            elseif type(RewardItem) == "string" then
              local itemIDStr, countStr = string.match(RewardItem, "^(%d+)=(%d+)$")
              if itemIDStr then
                table.insert(Rewarditems, {
                  ItemID = tonumber(itemIDStr),
                  Count = tonumber(countStr),
                  IsExtra = IsExtra
                })
              end
            end
          end
        end
      end
    end
  end
  local FragmentRewardList = self.HouseModule:GetFragmentRewardListByHouseID(HouseID)
  for _, FragReward in ipairs(FragmentRewardList) do
    table.insert(Rewarditems, FragReward)
  end
  return Rewarditems
end

function SM_Common_RealtySystem:GetFragmentRewardListByHouseID(HouseID)
  return self.HouseModule:GetFragmentRewardListByHouseID(HouseID)
end

function SM_Common_RealtySystem:GetIntelFragmentDisplayDataConst(HouseID)
  local Cur = self.HouseModule:GetFragmentCount(HouseID) or 0
  local Max = self.HouseModule:GetFragmentLimitNum(HouseID) or 0
  local DescList = self.HouseModule:GetFragmentDescListByHouseID(HouseID)
  local FragList = {}
  for _, Entry in ipairs(DescList) do
    FragList[#FragList + 1] = {
      LimitNum = Entry.LimitNum,
      Description = Entry.Description,
      bUnlocked = Cur >= Entry.LimitNum,
      UnLockIcon = Entry.UnLockIcon
    }
  end
  return _SP.SPUtil.MakeDeepConst({
    Cur = Cur,
    Max = Max,
    FragList = FragList
  })
end

function SM_Common_RealtySystem:GetHouseDispatchByHouseID(HouseID)
  return self.RealtyPatrolSystem:GetHouseDispatchByHouseID(HouseID)
end

function SM_Common_RealtySystem:GetHouseDispatch()
  return self.RealtyPatrolSystem:GetHouseDispatch()
end

function SM_Common_RealtySystem:OpenPatrolOverviewUI()
  self.PatrolOverviewSystem:OpenPatrolOverviewUI()
end

function SM_Common_RealtySystem:ReopenPatrolOverviewUIDelayed()
  local ViewModel = self:GetViewModel()
  if not ViewModel then
    return
  end
  ViewModel:StartTimer_Callback(0.01, self, self.OnReopenPatrolOverviewTimer, nil)
end

function SM_Common_RealtySystem:OnReopenPatrolOverviewTimer()
  self:OpenPatrolOverviewUI()
end

function SM_Common_RealtySystem:OpenHouseDetailByHouseID(HouseID)
  local GSDMod = self:GetOtherSubModule("GameplaySystemDispatcher")
  if GSDMod and GSDMod:CheckIsExclusivityStartedAndQueue("SM_Common_RealtySystem") then
    return
  end
  local BlockInfo = self.HouseModule:GetBlockInfoByHouseID(HouseID)
  if not BlockInfo then
    _SP.Logger.LogWarn("OpenHouseDetailByHouseID: BlockInfo not found for HouseID=%s", HouseID)
    return
  end
  local Detail_Lua = self.ViewModel and self.ViewModel:GetWidgetLuaObject("UMG_RealtySystem_DetailsScreen")
  local RealtyMainUI = self:GetSubModuleSystem("RealtyMainUI")
  local CurrentZoneID = RealtyMainUI and RealtyMainUI:GetCurrZoneID() or nil
  if (not CurrentZoneID or CurrentZoneID <= 0) and Detail_Lua then
    CurrentZoneID = Detail_Lua.CurZoneID
  end
  if (not CurrentZoneID or CurrentZoneID <= 0) and self.HouseModule.GetCurrentZoneIDAndMapID then
    CurrentZoneID = self.HouseModule:GetCurrentZoneIDAndMapID()
  end
  if Detail_Lua and Detail_Lua.CurZoneID == BlockInfo.ZoneID and Detail_Lua.CustomViewTabList then
    for Index, TabInfo in ipairs(Detail_Lua.CustomViewTabList) do
      if TabInfo.HouseID == HouseID then
        Detail_Lua:CustomViewClickedEvent(-1, Index)
        return
      end
    end
  end
  if CurrentZoneID and CurrentZoneID ~= BlockInfo.ZoneID then
    self.HouseModule:MoveCameraFromZoneToZoneForHouseJump(CurrentZoneID, BlockInfo.ZoneID)
    if RealtyMainUI and RealtyMainUI:SyncCurrentZoneState(BlockInfo.ZoneID, RealtyMainUI:GetAreaIndexByZoneID(BlockInfo.ZoneID), nil, {
      TargetZoneID = BlockInfo.ZoneID
    }) then
      _SP.Logger.Log("SM_Common_RealtySystem:OpenHouseDetailByHouseID synced target ZoneID = ", BlockInfo.ZoneID)
    end
  end
  _SP.SystemFunctionController:SwitchDependentGroup("RealtySystem", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RealtySystem", {
    TargetZoneID = BlockInfo.ZoneID
  })
  _SP.SystemFunctionController:SwitchDependentGroup("RealtySystemDetailUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RealtySystemDetailUI", {
    ZoneID = BlockInfo.ZoneID,
    BlockID = BlockInfo.BlockID
  })
end

function SM_Common_RealtySystem:OnRealtyLevelUpRewardUIActive(Params)
  self.RealtyLevelUpRewardUISwitchHandle = Params.SwitcherHandle
  local UIParams = Params.ActiveParams.RealtyLevelUpRewardUI
  local LevelUpReward_Lua = self.ViewModel:GetWidgetLuaObject("UMG_RealtySystem_RewardScreen")
  LevelUpReward_Lua:SetLevelUpInfo(UIParams)
  self:OpenWidget("UMG_RealtySystem_RewardScreen")
  self:EndConstructTransition("RewardActive")
  if self.LevelUpRewardHandle then
    self.LevelUpRewardHandle:OnSystemFunctionActiveFinish()
  end
end

function SM_Common_RealtySystem:OnRealtyLevelUpRewardUIDeActive()
  self:CloseWidget("UMG_RealtySystem_RewardScreen")
  if self.LevelUpRewardHandle then
    self.LevelUpRewardHandle:OnSystemFunctionDeActiveFinish()
  end
end

function SM_Common_RealtySystem:ExitLevelUpRewardUI()
  if self.RealtyLevelUpRewardUISwitchHandle then
    self.RealtyLevelUpRewardUISwitchHandle:OnSystemExit()
    self.RealtyLevelUpRewardUISwitchHandle = nil
  end
end

function SM_Common_RealtySystem:OpenCommonPopup(CommonPopupType, HouseID)
  local WidgetName = "UMG_RealtySystem_Tip"
  local CommonPopupLua = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if CommonPopupLua then
    local ControllerID = self.ViewModel:GetWidgetIDByWidgetName(WidgetName)
    if ControllerID and _SP.UIManager:IsWidgetOpened(ControllerID) then
      self.ViewModel:CloseWidget(WidgetName)
    end
    CommonPopupLua:InitData(CommonPopupType, HouseID)
    self:OpenWidget(WidgetName)
  else
    _SP.Logger.LogWarn("SM_Common_RealtySystem:OpenCommonPopup CommonPopupLua is nil!")
  end
end

function SM_Common_RealtySystem:OpenPopupSettlement(SettlementDataList)
  self.PatrolOverviewSystem:SetPatrolSettlementUIDataList(SettlementDataList)
  self:OpenWidget("UMG_RealtySystem_Popup_Settlement")
end

function SM_Common_RealtySystem:_BuildHouseEventData(house_id, house_type)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.system_level = tonumber(self.HouseModule:GetCurrentGrade())
  event_data.house_scene_id = self.HouseModule:GetHouseMapID(house_id)
  event_data.house_id = tonumber(house_id)
  event_data.house_type = tostring(house_type)
  return event_data
end

function SM_Common_RealtySystem:TrackDataReport_House_Enter()
  if not self.HouseModule then
    _SP.Logger.LogWarn("SM_Common_RealtySystem:TrackDataReport_House_Enter HouseModule is nil")
    return
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("HouseMain")
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.HouseSystem, config.SubCategoryType.House_Enter, event_data)
end

function SM_Common_RealtySystem:TrackDataReport_House_Leave()
  if not self.HouseModule then
    _SP.Logger.LogWarn("SM_Common_RealtySystem:TrackDataReport_House_Leave HouseModule is nil")
    return
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("HouseMain")
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.HouseSystem, config.SubCategoryType.House_Leave, event_data)
end

function SM_Common_RealtySystem:TrackDataReport_House_TrackClick(house_id, house_type)
  if not self.HouseModule then
    _SP.Logger.LogWarn("SM_Common_RealtySystem:TrackDataReport_House_TrackClick HouseModule is nil")
    return
  end
  self.HouseModule:TrackDataReport_House_TrackClick(house_id, house_type)
end

function SM_Common_RealtySystem:TrackDataReport_House_UntrackClick(house_id, house_type)
  if not self.HouseModule then
    _SP.Logger.LogWarn("SM_Common_RealtySystem:TrackDataReport_House_UntrackClick HouseModule is nil")
    return
  end
  self.HouseModule:TrackDataReport_House_UntrackClick(house_id, house_type)
end

function SM_Common_RealtySystem:TrackDataReport_House_Transaction(house_id, house_type, result_type)
  if not self.HouseModule then
    _SP.Logger.LogWarn("SM_Common_RealtySystem:TrackDataReport_House_Transaction HouseModule is nil")
    return
  end
  local event_data = self:_BuildHouseEventData(house_id, house_type)
  event_data.transaction_result = tostring(result_type)
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.HouseSystem, config.SubCategoryType.Click_House_Transaction, event_data)
end

function SM_Common_RealtySystem:TrackDataReport_House_LevelUp(house_id, house_type, result_type)
  if not self.HouseModule then
    _SP.Logger.LogWarn("SM_Common_RealtySystem:TrackDataReport_House_LevelUp HouseModule is nil")
    return
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.system_level = tonumber(self.HouseModule:GetCurrentGrade())
  event_data.house_id = tonumber(house_id)
  event_data.house_type = tostring(house_type)
  event_data.level_up_result = tostring(result_type)
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.HouseSystem, config.SubCategoryType.Click_House_Level_Up, event_data)
end

function SM_Common_RealtySystem:TrackDataReport_House_HouseTransaction(Params)
  if not self.HouseModule then
    _SP.Logger.LogWarn("SM_Common_RealtySystem:TrackDataReport_House_HouseTransaction HouseModule is nil")
    return
  end
  Params = Params or {}
  local M = tonumber(Params.region_purchased_count) or 0
  local N = tonumber(Params.region_total_count) or 0
  local rate_before = 0
  local rate_after = 0
  if N > 0 then
    rate_after = math.floor(M / N * 100)
    local IsInteriorHouse = Params.house_type == _SP.CommonEnumType.EnmHouseType.Interior
    rate_before = math.floor((M - (IsInteriorHouse and 0 or 1)) / N * 100)
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.system_level = tonumber(self.HouseModule:GetCurrentGrade())
  event_data.house_id = tonumber(Params.house_id)
  event_data.house_type = tostring(Params.house_type)
  event_data.house_scene_id = self.HouseModule:GetHouseMapID(Params.house_id)
  event_data.region_purchase_rate_before = tonumber(rate_before)
  event_data.region_purchase_rate = tonumber(rate_after)
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.HouseSystem, config.SubCategoryType.House_Transaction, event_data)
end

return SM_Common_RealtySystem

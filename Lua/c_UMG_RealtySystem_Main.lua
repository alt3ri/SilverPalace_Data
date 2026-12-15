local c_UMG_RealtySystem_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DISPATCH_STATE_SYNC_INTERVAL = 1

function c_UMG_RealtySystem_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CP_Legend_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_CumulativeEarnings_ProgressBar_CumulativeEarnings_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_CumulativeEarnings_Img_Bar_Full_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_CumulativeEarnings_RedDot_Claim_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_CumulativeEarnings_Text_CumulativeEarnings_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_Text_State_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_InputPrompt_Claim_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_Text_YieldPerUnit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_Text_YieldPerUnit_Grey_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_ManagementLevel_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_ManagementLevel_InputPrompt_Upgrade_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_ManagementLevel_UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_Reward_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_SwitchBtn_InputPrompt_Switch_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_SwitchBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_TertiaryTab_List_Btn_Previous_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_TertiaryTab_List_Btn_Next_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_ClaimableTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Btn_Deploy_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_Btn_Deploy_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Deploy_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_ProgressBar_CumulativeEarnings_Revenue_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_NavigateBtn_Text_Tracking_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_SwitchBtn_Text_PurchaseRate_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_SwitchBtn_Text_SwitchArea_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_QuestTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_ManagementLevel_Text_LevelTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Reward_Text_Quest_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Reward_Ani_Text_Quest_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Quest_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ClaimTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_SwitchBtn_Panel_Stat_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_SwitchBtn_Text_Stat_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_Text_CumulativeEarnings_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_ProgressBar_IntelligenceIncome_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_CumulativeEarnings_Text_YieldPerUnit_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_Ol_Time_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_CumulativeEarnings_Ol_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Btn_Deploy_Overlay_ClaimableTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_Btn_Deploy_Text_ClaimTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Btn_Deploy_Text_Deploy_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_CumulativeEarnings_Sw_Tag_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_CumulativeEarnings_ProgressBar_IntelligenceIncome_Revenue_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_CumulativeEarnings_ProgressBar_CumulativeEarnings_Revenue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.HouseModule = self:GetOtherSubModule("House")
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.RealtyMainUI = self:GetSubModuleSystem("RealtyMainUI")
  self.CumulativeEarnings = self.WidgetBP.UMG_RS_CumulativeEarnings
  self.QuestItemListControllerPath = "Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/lt_RealtySystem_QuestList"
  self.AttrIconListControllerPath = "Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/lt_RealtySystem_AttrList"
  self.AreaListControllerPath = "Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/lt_RealtySystem_AreaList"
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.HouseIconControllerIDList = {}
  self.UILoadHandleTable = {}
  self.BlockID2ControllerIDTable = {}
  self.P_MapData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  self.TotalIncome = 0
  self.TotalIntelIncome = 0
  self._IntelIncomePerMinute = 0
  self.IncomePercent = 0
  self.IntelIncomePercent = 0
  self.bPlayedIncomeAni = false
  self.EReceivedState = {
    Received = 3,
    Full = 2,
    InCD = 1
  }
  self.ReceivedTextColorList = {}
  self.ValidInputKeyList = {
    UE.EUINavigationInputKey.LThumbstick_Top,
    UE.EUINavigationInputKey.LThumbstick_Bottom,
    UE.EUINavigationInputKey.LThumbstick_Left,
    UE.EUINavigationInputKey.LThumbstick_Right
  }
  self:InitDynamicHouseIconLoadHandle()
  self:RegisterHouseDelegateEvent()
  self:CreateQuestItemListHandle()
  self:CreateAttrIconListHandle()
  self:CreateAreaListHandle()
  self:RegisterRedDot()
end

function c_UMG_RealtySystem_Main:OnUnInitialize()
  self:_ClearDetailReturnEntrance()
  self:UnRegisterIntelIncomeDelegate()
  self:ClearQuestItemListHandle()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:UnRegisterHouseDelegateEvent()
  self:ClearAttrIconListHandle()
  self:ClearAreaListHandle()
  self:ClearRedDot()
  for _, UIHandle in pairs(self.UILoadHandleTable) do
    if UIHandle then
      UIHandle:ReleaseAll()
    end
  end
  self.UILoadHandleTable = {}
end

function c_UMG_RealtySystem_Main:OnShow()
  self:InitTopBarBranding()
  self:InitReceivedStateTextColor()
  self:InitTransText()
  self:RegisterIntelIncomeDelegate()
  self:_RefreshIntelIncomeData()
  self:_RequestIntelCenterInfo(true)
  self._DispatchStateSyncElapsed = 0
  self:_SyncDispatchState()
  self:RefreshUI()
  self:CreateCurrencyWidget()
  self:ResetEarningsProgressBar()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_RealtySystem_Main:InitTopBarBranding()
  local TopBarBranding = self.ParentSubModule.SubModuleConfig.TopBarBranding
  local BrandingText = _SP.MultiLanguageManager:GetLanguageTransData(TopBarBranding.TitleLocID)
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_Title("")
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_System(BrandingText)
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetTitleVisable(false)
  if self.IconLoader and TopBarBranding.IconPath then
    self.IconLoader:LoadIcon(TopBarBranding.IconPath, self, self.OnLoadTopTitleIcon)
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 2)
end

function c_UMG_RealtySystem_Main:OnHidden()
  self:_ClearDetailReturnEntrance()
  self.RealtyMainUI:CancelContinueClaimIncome()
  self:UnRegisterIntelIncomeDelegate()
  self._IntelIncomeQueryMinute = nil
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self:ResetEarningsProgressBar()
  self._PropsTipsQuantityFormatPending = nil
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self._DispatchStateSyncElapsed = nil
end

function c_UMG_RealtySystem_Main:OnCoreTick(DeltaTime)
  self:_TickDetailReturnEntrance(DeltaTime)
  self:RefreshEarningsProgressBar()
  self._DispatchStateSyncElapsed = (self._DispatchStateSyncElapsed or 0) + (DeltaTime or 0)
  if self._DispatchStateSyncElapsed >= DISPATCH_STATE_SYNC_INTERVAL then
    self._DispatchStateSyncElapsed = self._DispatchStateSyncElapsed % DISPATCH_STATE_SYNC_INTERVAL
    self:_SyncDispatchState()
    self:_RefreshIntelIncomeData()
    self:_RequestIntelCenterInfo(false)
  end
end

function c_UMG_RealtySystem_Main:_SyncDispatchState()
  if not self.HouseModule or not _SP.GameTimeClockSystem:IsServerTimeValid() then
    return
  end
  local AllDispatchInfo = self.HouseModule:GatAllDispatchInfoConst() or {}
  for HouseID, DispatchInfo in pairs(AllDispatchInfo) do
    if DispatchInfo.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching then
      self.HouseModule:GetDispatchInfoConst(HouseID)
    end
  end
end

function c_UMG_RealtySystem_Main:OnLoadIcon(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromTexture(Image)
  end
end

function c_UMG_RealtySystem_Main:OnLoadTopTitleIcon(Image)
  if Image then
    self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetIcon(Image)
  end
end

function c_UMG_RealtySystem_Main:OnExpChange(CurrExp, OldExp)
  self:RefreshCumulativeEarnings()
  self:RefreshLevelIcon()
end

function c_UMG_RealtySystem_Main:OnGradeUp(CurrGrade, OldGrade)
  self:RefreshAttrIconList()
  self:RefreshEarningsProgressBar()
  self:RefreshCumulativeEarnings()
  self:RefreshLevelIcon()
  if OldGrade ~= CurrGrade then
    self.WidgetBP.UMG_RS_ManagementLevel:PlayAnimation(self.WidgetBP.UMG_RS_ManagementLevel.Lv_Up)
  end
  local bIsNeedShow, LevelUpRewards = self.RealtyMainUI:GetIsNeedShowLevelUpRewardUI(OldGrade, CurrGrade)
  if bIsNeedShow then
    _SP.SystemFunctionController:SwitchDependentGroup("RealtyLevelUpRewardUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RealtyLevelUpRewardUI", {
      OldGrade = OldGrade,
      CurrGrade = CurrGrade,
      LevelUpRewards = LevelUpRewards
    })
  else
    _SP.Logger.LogFormat("c_UMG_RealtySystem_Main OnGradeUp bIsNeedShow:%s", bIsNeedShow)
  end
end

function c_UMG_RealtySystem_Main:OnDispatchFinished()
  self:RefreshTopRightDispatchPanel()
  local CurrZoneIndex = self.RealtyMainUI:GetCurrentZoneIDByAreaIndex()
  if CurrZoneIndex > 0 then
    self:RefreshHouseIcon(CurrZoneIndex)
  end
end

function c_UMG_RealtySystem_Main:OnTargetSatisfactionChange(TargetSatisfactionChangedList)
  self:RefreshQuestItemList(true)
end

function c_UMG_RealtySystem_Main:OnTargetValueChange(TargetValueChangedList)
  self:RefreshQuestItemList(true)
end

function c_UMG_RealtySystem_Main:OnHouseV2StateChange()
  self:RefreshUI()
end

function c_UMG_RealtySystem_Main:OnTargetGroupRewardResponse(TargetInfo)
  self:RefreshTargetGroupRewardResponse(TargetInfo)
end

function c_UMG_RealtySystem_Main:OnTargetGroupChange(NewGroupID)
  self.RealtyMainUI:BuildCurrentTargetIDList(NewGroupID)
  self:RefreshUI()
end

function c_UMG_RealtySystem_Main:PrepareDetailReturnEntrance(ZoneID)
  self:_ClearDetailReturnEntrance()
  self._DetailReturnEntrance = {
    ZoneID = ZoneID,
    bCameraStarting = true,
    bCameraStarted = false,
    bWaitingForCamera = false,
    bInPlayed = false
  }
  self:SetWidgetLuaBindingValue("CP_Legend_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_Main:EndDetailReturnCameraStartScope()
  if self._DetailReturnEntrance then
    self._DetailReturnEntrance.bCameraStarting = false
  end
end

function c_UMG_RealtySystem_Main:_ClearDetailReturnEntrance()
  self._DetailReturnEntrance = nil
end

function c_UMG_RealtySystem_Main:PlayCommonStateAnimation(TargetState, bIncludeDescendants)
  local bPlayed = c_UMG_RealtySystem_Main.Super.PlayCommonStateAnimation(self, TargetState, bIncludeDescendants)
  local Entrance = self._DetailReturnEntrance
  if not ("Common_In" == TargetState and Entrance) or Entrance.bInPlayed then
    return bPlayed
  end
  self:_SetDetailReturnHouseIconAnimation(false)
  if Entrance.RemainingSeconds == nil then
    Entrance.RemainingSeconds = math.max(self.ParentSubModule.SubModuleConfig.DetailReturnHouseIconInDelay, 0)
  end
  self:_TickDetailReturnEntrance(0)
  return bPlayed
end

function c_UMG_RealtySystem_Main:_SetDetailReturnHouseIconAnimation(bPlay)
  local Entrance = self._DetailReturnEntrance
  local ZoneData = self.RealtyMainUI:GetHouseZoneData(Entrance.ZoneID) or {}
  for HouseType, BlockIDs in pairs(ZoneData.HouseType2BlockIDMap or {}) do
    local ControllerIDs = self.HouseIconControllerIDList[HouseType] or {}
    for Index, BlockID in ipairs(BlockIDs) do
      local ControllerID = ControllerIDs[Index]
      local IconController = ControllerID and self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
      if IconController and IconController.BlockID == BlockID then
        local Widget = IconController.WidgetBP
        if Widget and Widget:IsValid() and Widget.Common_In then
          if bPlay then
            self:PlayUserWidgetAnimation({WidgetBP = Widget, AnimationName = "Common_In"})
          else
            self:StopUserWidgetAnimation(Widget, "Common_In")
          end
        end
      end
    end
  end
end

function c_UMG_RealtySystem_Main:_TickDetailReturnEntrance(DeltaTime)
  local Entrance = self._DetailReturnEntrance
  if not Entrance or Entrance.RemainingSeconds == nil then
    return
  end
  Entrance.RemainingSeconds = Entrance.RemainingSeconds - (DeltaTime or 0)
  if Entrance.RemainingSeconds > 0 then
    return
  end
  Entrance.RemainingSeconds = nil
  Entrance.bInPlayed = true
  self:SetWidgetLuaBindingValue("CP_Legend_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:_SetDetailReturnHouseIconAnimation(true)
  if not Entrance.bWaitingForCamera then
    self:_ClearDetailReturnEntrance()
  end
end

function c_UMG_RealtySystem_Main:OnCameraMoveStarted()
  local Entrance = self._DetailReturnEntrance
  if Entrance and Entrance.bCameraStarting and not Entrance.bCameraStarted then
    Entrance.bCameraStarted = true
    Entrance.bWaitingForCamera = true
    return
  end
  self:_ClearDetailReturnEntrance()
  self:SetWidgetLuaBindingValue("CP_Legend_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_Main:OnCameraMoveFinished()
  local Entrance = self._DetailReturnEntrance
  if Entrance and Entrance.bWaitingForCamera then
    Entrance.bWaitingForCamera = false
    if Entrance.bInPlayed then
      self:_ClearDetailReturnEntrance()
    end
    return
  end
  self:SetWidgetLuaBindingValue("CP_Legend_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_Main:OnHouseV2LevelUp(HouseID, HouseLevel)
  local CurrZoneIndex = self.RealtyMainUI:GetCurrentZoneIDByAreaIndex()
  if CurrZoneIndex > 0 then
    self:RefreshHouseIcon(CurrZoneIndex)
  end
  self:RefreshAttrIconList()
end

function c_UMG_RealtySystem_Main:OnDispatchChanged(...)
  self._bBatchClaimRequesting = false
  local CurrZoneIndex = self.RealtyMainUI:GetCurrentZoneIDByAreaIndex()
  if CurrZoneIndex > 0 then
    self:RefreshHouseIcon(CurrZoneIndex)
  end
  self:RefreshTopRightDispatchPanel()
  self:RefreshIntelIncomeProgressBar()
end

function c_UMG_RealtySystem_Main:OnHousePropertyChange(ChangedProperties)
  self:RefreshAttrIconList()
end

function c_UMG_RealtySystem_Main:OnAreaSwitch(PrevZoneID, TargetAreaIndex, TargetMapID)
  self:RefreshAreaList(TargetMapID)
  if self.AreaListHandle then
    self.AreaListHandle:OnAreaClicked(_, TargetAreaIndex, TargetMapID, false, PrevZoneID)
  end
end

function c_UMG_RealtySystem_Main:OnHouseIconLoadedFinish(ZoneID)
  local LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_RealtySystem_ListScreen")
  if LuaObject and LuaObject.bIsShow then
    _SP.Logger.LogFormat("c_UMG_RealtySystem_Main OnHouseIconLoadedFinish UMG_RealtySystem_ListScreen is showing, return")
    return
  end
  local HouseZoneData = self.RealtyMainUI:GetHouseZoneData(ZoneID) or {}
  local HouseType2BlockIDMap = HouseZoneData.HouseType2BlockIDMap or {}
  local BlockID2ControllerIDTable = self.RealtyMainUI:GetBlockControllerIDTable()
  local HouseTypeList = {
    _SP.DataManager.DataEnumTypeConfig.HouseType.Central,
    _SP.DataManager.DataEnumTypeConfig.HouseType.Landmark,
    _SP.DataManager.DataEnumTypeConfig.HouseType.Intel,
    _SP.DataManager.DataEnumTypeConfig.HouseType.Surround
  }
  local TargetBlockID
  for i = 1, #HouseTypeList do
    local HouseType = HouseTypeList[i]
    local BlockIDs = HouseType2BlockIDMap[HouseType]
    if _SP.SPUtil.CountTableNum(BlockIDs) > 0 then
      TargetBlockID = BlockIDs[1]
      break
    end
  end
  _SP.Logger.LogFormat("c_UMG_RealtySystem_Main \230\136\191\228\186\167\229\155\190\230\160\135\229\138\160\232\189\189\231\187\147\230\157\159 \231\155\174\230\160\135\229\140\186\229\157\151(\230\136\191\228\186\167\229\155\190\230\160\135)ID:%s, BlockID2ControllerIDTable:%s", TargetBlockID, _SP.SPUtil.print_r_dump(BlockID2ControllerIDTable))
  if TargetBlockID and BlockID2ControllerIDTable[TargetBlockID] then
    local IconWidgetBP = self.ViewModel:GetWidgetBlueprintObjectByID(BlockID2ControllerIDTable[TargetBlockID])
    _SP.Logger.LogFormat("c_UMG_RealtySystem_Main \230\136\191\228\186\167\229\155\190\230\160\135\229\138\160\232\189\189\231\187\147\230\157\159 TargetBlockID:%s IconWidgetBP:%s BlockID2ControllerIDTable:%s", TargetBlockID, IconWidgetBP, _SP.SPUtil.print_r_dump(BlockID2ControllerIDTable))
    if IconWidgetBP then
      _SP.Logger.LogFormat("c_UMG_RealtySystem_Main OnHouseIconLoadedFinish SwitchFocus IconWidgetBP")
      if self.WidgetBP and self.WidgetBP.CP_Legend then
        _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP.CP_Legend, IconWidgetBP, true)
      end
      _SP.UIManager:SwitchFocus(IconWidgetBP)
    end
  end
end

function c_UMG_RealtySystem_Main:OnHouseV2ClaimIncome(HouseList, bIsClaimedIncome)
  self:RefreshEarningsProgressBar()
  self:RefreshCumulativeEarnings()
  if not bIsClaimedIncome then
    return
  end
  local StartWidget = self.WidgetBP.UMG_RS_CumulativeEarnings.Icon_Coin_Deco
  local CurrenyList = self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group.UniFallView_Currency
  if CurrenyList then
    local EntryWidget = CurrenyList:GetEntryWidgetFromItem(0)
    if EntryWidget then
      self.WidgetBP.VX_Spline:SetSplineStartAndEndPosition(StartWidget, 0.5, 0.5, 0, 0, EntryWidget.Img_Icon, 0.5, 0.5, 0, 0)
      self.WidgetBP:PlayAnimation(self.WidgetBP.ClaimEarnings)
    end
  end
end

function c_UMG_RealtySystem_Main:OnTargetJumpRegion(ZoneID)
  if not ZoneID or not self.RealtyMainUI then
    return
  end
  if not self.RealtyMainUI:IsZoneUnlocked(ZoneID) then
    if self.PopupModule then
      self.PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.ZoneLocked)
    end
    return
  end
  if self.RealtyMainUI:GetCurrZoneID() == ZoneID then
    return
  end
  _SP.SystemFunctionController:SwitchDependentGroup("RealtySystem", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RealtySystem", {TargetZoneID = ZoneID})
end

function c_UMG_RealtySystem_Main:OnTargetJumpHouse(HouseID)
  if not HouseID then
    return
  end
  local BlockInfo = self.HouseModule:GetBlockInfoByHouseID(HouseID)
  if not BlockInfo then
    _SP.Logger.LogWarn("OnTargetJumpHouse: BlockInfo not found for HouseID=%s", HouseID)
    return
  end
  if not self.RealtyMainUI:IsZoneUnlocked(BlockInfo.ZoneID) then
    if self.PopupModule then
      self.PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.ZoneLocked)
    end
    return
  end
  local GSDMod = self:GetOtherSubModule("GameplaySystemDispatcher")
  if GSDMod and GSDMod:CheckIsExclusivityStartedAndQueue("c_UMG_RealtySystem_Main") then
    return
  end
  self.ParentSubModule:OpenHouseDetailByHouseID(HouseID)
end

function c_UMG_RealtySystem_Main:RegisterHouseDelegateEvent()
  if self.HouseModule then
    self.OnExpChangeDelegateID = self.HouseModule:RegisterExpChangeDelegate(self, self.OnExpChange)
    self.OnGradeUpDelegateID = self.HouseModule:RegisterGradeUpDelegate(self, self.OnGradeUp)
    self.OnDispatchFinishedDeleID = self.HouseModule:RegisterDispatchFinishedDelegate(self, self.OnDispatchFinished)
    self.OnTargetSatisfactionChangeDeleID = self.HouseModule:RegisterTargetSatisfactionChangeDelegate(self, self.OnTargetSatisfactionChange)
    self.OnTargetValueChangeDeleID = self.HouseModule:RegisterTargetValueChangeDelegate(self, self.OnTargetValueChange)
    self.OnHouseV2ChangeStateDeleID = self.HouseModule:RegisterHouseV2ChangeStateDelegate(self, self.OnHouseV2StateChange)
    self.OnTargetGroupRewardResponseDeleID = self.HouseModule:RegisterTargetRewardResponseDelegate(self, self.OnTargetGroupRewardResponse)
    self.OnTargetGroupChangeDeleID = self.HouseModule:RegisterTargetGroupChangeDelegate(self, self.OnTargetGroupChange)
    self.OnCameraMoveStartDeleID = self.HouseModule:RegisterCameraMoveStartedDelegate(self, self.OnCameraMoveStarted)
    self.OnCameraMoveFinishedDeleID = self.HouseModule:RegisterCameraMoveFinishedDelegate(self, self.OnCameraMoveFinished)
    self.OnHouseV2LevelUpDeleID = self.HouseModule:RegisterHouseV2LevelUpDelegate(self, self.OnHouseV2LevelUp)
    self.OnDispatchChangedDeleID = self.HouseModule:RegisterOnDispatchChanged(self, self.OnDispatchChanged)
    self.OnHousePropertyChangeDeleID = self.HouseModule:RegisterHousePropertyChangeDelegate(self, self.OnHousePropertyChange)
    self.OnZoneSwitchDeleID = self.RealtyMainUI:RegisterZoneSwitchDelegate(self, self.OnAreaSwitch)
    self.OnHouseIconLoadedFinishDeleID = self.RealtyMainUI:RegisterHouseIconLoadedFinishDelegate(self, self.OnHouseIconLoadedFinish)
    self.OnHouseV2ClaimIncomeDeleID = self.HouseModule:RegisterHouseV2ClaimIncomeDelegate(self, self.OnHouseV2ClaimIncome)
    self.OnTargetJumpRegionHandle = self.HouseModule:RegisterTargetJumpRegionDelegate(self, self.OnTargetJumpRegion)
    self.OnTargetJumpHouseHandle = self.HouseModule:RegisterTargetJumpHouseDelegate(self, self.OnTargetJumpHouse)
  end
end

function c_UMG_RealtySystem_Main:UnRegisterHouseDelegateEvent()
  if self.OnExpChangeDelegateID then
    self.HouseModule:UnRegisterExpChangeDelegate(self.OnExpChangeDelegateID)
    self.OnExpChangeDelegateID = nil
  end
  if self.OnGradeUpDelegateID then
    self.HouseModule:UnRegisterGradeUpDelegate(self.OnGradeUpDelegateID)
    self.OnGradeUpDelegateID = nil
  end
  if self.OnDispatchFinishedDeleID then
    self.HouseModule:UnRegisterDispatchFinishedDelegate(self.OnDispatchFinishedDeleID)
    self.OnDispatchFinishedDeleID = nil
  end
  if self.OnTargetSatisfactionChangeDeleID then
    self.HouseModule:UnRegisterTargetSatisfactionChangeDelegate(self.OnTargetSatisfactionChangeDeleID)
    self.OnTargetSatisfactionChangeDeleID = nil
  end
  if self.OnTargetValueChangeDeleID then
    self.HouseModule:UnRegisterTargetValueChangeDelegate(self.OnTargetValueChangeDeleID)
    self.OnTargetValueChangeDeleID = nil
  end
  if self.OnHouseV2ChangeStateDeleID then
    self.HouseModule:UnRegisterHouseV2ChangeStateDelegate(self.OnHouseV2ChangeStateDeleID)
    self.OnHouseV2ChangeStateDeleID = nil
  end
  if self.OnTargetGroupRewardResponseDeleID then
    self.HouseModule:UnRegisterTargetRewardResponseDelegate(self.OnTargetGroupRewardResponseDeleID)
    self.OnTargetGroupRewardResponseDeleID = nil
  end
  if self.OnTargetGroupChangeDeleID then
    self.HouseModule:UnRegisterTargetGroupChangeDelegate(self.OnTargetGroupChangeDeleID)
    self.OnTargetGroupChangeDeleID = nil
  end
  if self.OnCameraMoveStartDeleID then
    self.HouseModule:UnRegisterCameraMoveStartedDelegate(self.OnCameraMoveStartDeleID)
    self.OnCameraMoveStartDeleID = nil
  end
  if self.OnCameraMoveFinishedDeleID then
    self.HouseModule:UnRegisterCameraMoveFinishedDelegate(self.OnCameraMoveFinishedDeleID)
    self.OnCameraMoveFinishedDeleID = nil
  end
  if self.OnHouseV2LevelUpDeleID then
    self.HouseModule:UnRegisterHouseV2LevelUpDelegate(self.OnHouseV2LevelUpDeleID)
    self.OnHouseV2LevelUpDeleID = nil
  end
  if self.OnDispatchChangedDeleID then
    self.HouseModule:UnRegisterOnDispatchChanged(self.OnDispatchChangedDeleID)
    self.OnDispatchChangedDeleID = nil
  end
  if self.OnHousePropertyChangeDeleID then
    self.HouseModule:UnRegisterHousePropertyChangeDelegate(self.OnHousePropertyChangeDeleID)
    self.OnHousePropertyChangeDeleID = nil
  end
  if self.OnZoneSwitchDeleID then
    self.RealtyMainUI:UnRegisterZoneSwitchDelegate(self.OnZoneSwitchDeleID)
    self.OnZoneSwitchDeleID = nil
  end
  if self.OnHouseIconLoadedFinishDeleID then
    self.RealtyMainUI:UnRegisterHouseIconLoadedFinishDelegate(self.OnHouseIconLoadedFinishDeleID)
    self.OnHouseIconLoadedFinishDeleID = nil
  end
  if self.OnHouseV2ClaimIncomeDeleID then
    self.HouseModule:UnRegisterHouseV2ClaimIncomeDelegate(self.OnHouseV2ClaimIncomeDeleID)
    self.OnHouseV2ClaimIncomeDeleID = nil
  end
  if self.OnTargetJumpRegionHandle then
    self.HouseModule:UnRegisterTargetJumpRegionDelegate(self.OnTargetJumpRegionHandle)
    self.OnTargetJumpRegionHandle = nil
  end
  if self.OnTargetJumpHouseHandle then
    self.HouseModule:UnRegisterTargetJumpHouseDelegate(self.OnTargetJumpHouseHandle)
    self.OnTargetJumpHouseHandle = nil
  end
end

function c_UMG_RealtySystem_Main:InitReceivedStateTextColor()
  local TextColorTable = self.WidgetBP.UMG_RS_CumulativeEarnings.TextColor:ToTable()
  local ReceivedTextColorList, DefaultLinearColor = {}, self.WidgetBP.UMG_RS_CumulativeEarnings.Text_State.ColorAndOpacity.SpecifiedColor
  for _, Index in pairs(self.EReceivedState) do
    local LinearColor = TextColorTable[Index] or DefaultLinearColor
    if LinearColor then
      local SlateColor = UE.FSlateColor()
      SlateColor.SpecifiedColor = LinearColor
      ReceivedTextColorList[Index] = SlateColor
    end
  end
  self.ReceivedTextColorList = ReceivedTextColorList
end

function c_UMG_RealtySystem_Main:InitTransText()
  self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_InputPrompt_Claim_Txt_Key_Text", "<img id=\"Gamepad_FaceButton_Top\"/>")
  self:SetWidgetLuaBindingValue("InputPrompt_Reward_Txt_Key_Text", "<img id=\"Gamepad_DPad_Left\"/>")
  self:SetWidgetLuaBindingValue("UMG_RS_TertiaryTab_List_Btn_Next_UMG_InputPrompt_Txt_Key_Text", "<img id=\"Gamepad_RightShoulder\"/>")
  self:SetWidgetLuaBindingValue("UMG_RS_TertiaryTab_List_Btn_Previous_UMG_InputPrompt_Txt_Key_Text", "<img id=\"Gamepad_LeftShoulder\"/>")
  self:SetWidgetLuaBindingValue("UMG_RS_Btn_Deploy_InputPrompt_Txt_Key_Text", "<img id=\"Gamepad_FaceButton_Left\"/>")
  self:SetWidgetLuaBindingValue("UMG_RS_SwitchBtn_InputPrompt_Switch_Txt_Key_Text", "<img id=\"Gamepad_Special_Left\"/>")
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", 1000001026)
  self:SetWidgetLuaBindingLocalizedText("Text_QuestTitle_Text", self.ParentSubModule.SubModuleConfig.LocID.QuestTitle)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_ManagementLevel_Text_LevelTitle_Text", self.ParentSubModule.SubModuleConfig.LocID.LevelTitle)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Reward_Text_Quest_1_Text", self.ParentSubModule.SubModuleConfig.LocID.Quest_1)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Reward_Ani_Text_Quest_1_Text", self.ParentSubModule.SubModuleConfig.LocID.Quest_1)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Btn_Deploy_Text_ClaimTips_Text", self.ParentSubModule.SubModuleConfig.LocID.PatrolClaimTips)
end

function c_UMG_RealtySystem_Main:InitDynamicHouseIconLoadHandle()
  local DynamicWidgetPanelInfo = self.RealtyMainUI:GetDynamicHouseWidgetPanelInfo()
  for HouseTypeFlag, WidgetList in pairs(DynamicWidgetPanelInfo) do
    local WidgetName = WidgetList.WidgetName
    local UILoadHandle
    if not self.UILoadHandleTable[WidgetList.WidgetName] then
      UILoadHandle = _SP.UIManager:RequestUILoadHandle({WidgetList}, self.ParentSubModule, WidgetList.WidgetName)
      self.UILoadHandleTable[WidgetList.WidgetName] = UILoadHandle
    else
      UILoadHandle = self.UILoadHandleTable[WidgetName]
    end
    if UILoadHandle then
      UILoadHandle:BindWidgetCreatedEvent(self, self.OnDynamicHouseIconCreated, HouseTypeFlag)
      UILoadHandle:LoadWidget()
    end
  end
end

function c_UMG_RealtySystem_Main:RefreshUI()
  self:RefreshQuestItemList()
  self:RefreshAttrIconList()
  self:RefreshAreaList()
  self:RefreshEarningsProgressBar()
  self:RefreshCumulativeEarnings()
  self:RefreshLevelIcon()
  self:RefreshTopRightDispatchPanel()
end

function c_UMG_RealtySystem_Main:CreateQuestItemListHandle()
  self:ClearQuestItemListHandle()
  self.QuestItemListHandle = _SP.MakeClass(self.QuestItemListControllerPath).New(self.ViewModel, self, self.WidgetBP)
end

function c_UMG_RealtySystem_Main:ClearQuestItemListHandle()
  if self.QuestItemListHandle then
    self.QuestItemListHandle:OnDestruct()
    self.QuestItemListHandle = nil
  end
end

function c_UMG_RealtySystem_Main:RefreshQuestItemList(bInPlace)
  if self.QuestItemListHandle then
    self.QuestItemListHandle:RefreshUI(bInPlace)
  end
end

function c_UMG_RealtySystem_Main:CreateAttrIconListHandle()
  self:ClearAttrIconListHandle()
  self.AttrIconListHandle = _SP.MakeClass(self.AttrIconListControllerPath).New(self.ViewModel, self, self.WidgetBP.UMG_RS_CumulativeEarnings.UniFallView_Attribute)
end

function c_UMG_RealtySystem_Main:ClearAttrIconListHandle()
  if self.AttrIconListHandle then
    self.AttrIconListHandle:OnDestruct()
    self.AttrIconListHandle = nil
  end
end

function c_UMG_RealtySystem_Main:RefreshAttrIconList()
  if self.AttrIconListHandle then
    self.AttrIconListHandle:RefreshUI()
  end
end

function c_UMG_RealtySystem_Main:CreateAreaListHandle()
  self:ClearAreaListHandle()
  self.AreaListHandle = _SP.MakeClass(self.AreaListControllerPath).New(self.ViewModel, self, self.WidgetBP.UMG_RS_TertiaryTab_List)
end

function c_UMG_RealtySystem_Main:RegisterRedDot()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_Main:RegisterRedDot \230\137\190\228\184\141\229\136\176RedDotUIModule")
    return
  end
  self._idleRedID = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.House_Idle, self.WidgetBP.UMG_RS_CumulativeEarnings.RedDot_Claim)
  self._levelRedID = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.House_Level, self.WidgetBP.UMG_RS_ManagementLevel.RedDot_Upgrade)
  self._dispatchRedID = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.House_Dispatch, self.WidgetBP.UMG_RS_Btn_Deploy.RedDot_Deploy)
end

function c_UMG_RealtySystem_Main:ClearRedDot()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_Main:ClearRedDot \230\137\190\228\184\141\229\136\176RedDotUIModule")
    return
  end
  if self._idleRedID then
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self._idleRedID)
    self._idleRedID = nil
  end
  if self._levelRedID then
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self._levelRedID)
    self._levelRedID = nil
  end
  if self._dispatchRedID then
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self._dispatchRedID)
    self._dispatchRedID = nil
  end
end

function c_UMG_RealtySystem_Main:ClearAreaListHandle()
  if self.AreaListHandle then
    self.AreaListHandle:OnDestruct()
    self.AreaListHandle = nil
  end
end

function c_UMG_RealtySystem_Main:RefreshAreaList(TargetMapID)
  if not TargetMapID then
    local SystemActiveParams = self.RealtyMainUI:GetSystemActiveParams() or {}
    TargetMapID = SystemActiveParams.TargetMapID
  end
  if not TargetMapID then
    local _, DefaultMapID = self.HouseModule:GetDefaultOpenZoneIDAndMapID()
    if not DefaultMapID then
      local _, CurrMapID = self.HouseModule:GetCurrentZoneIDAndMapID()
      DefaultMapID = CurrMapID
    end
    TargetMapID = DefaultMapID
  end
  if self.AreaListHandle then
    self.AreaListHandle:RefreshUI(TargetMapID)
  end
  if TargetMapID then
    local PurchaseRate = self.HouseModule:GetRegionFinishRate(TargetMapID)
    local PurchasedCount, HouseTypeCount, _ = self.HouseModule:GetRegionFinishRateByHouseType(TargetMapID, _SP.DataManager.DataEnumTypeConfig.HouseType.Interior)
    local FormattedPurchaseRate = string.format("%d%%", math.floor(PurchaseRate * 100))
    local prefix = string.format("%s: ", _SP.MultiLanguageManager:GetLanguageTransData(1920100254))
    self:SetWidgetLuaBindingValue("UMG_RS_SwitchBtn_Text_PurchaseRate_Text", prefix .. FormattedPurchaseRate)
    local MapNameID = self.RealtyMainUI:GetMapName(TargetMapID)
    if MapNameID then
      self:SetWidgetLuaBindingLocalizedText("UMG_RS_SwitchBtn_Text_SwitchArea_Text", MapNameID)
    end
    self:SetWidgetLuaBindingValue("UMG_RS_SwitchBtn_Panel_Stat_Visibility", HouseTypeCount > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_RS_SwitchBtn_Text_Stat_Text", string.format("%s/%s", PurchasedCount, HouseTypeCount))
  end
end

function c_UMG_RealtySystem_Main:CreateCurrencyWidget()
  local CurrencyInfoList = {}
  local MoneyIconWidgetNames = {
    "Icon_Coin_Deco",
    "Icon_Coin_Deco_1"
  }
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if CurrencyController then
    local CurrencyBarItemList = self.HouseModule:GetCurrencyBarItemList() or {}
    local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    if ItemTableReader then
      for i, BarItem in ipairs(CurrencyBarItemList) do
        local MoneyItemID = ItemTableReader:GetMoneyItemID(BarItem.MoneyType)
        local MoneyItemInfo = ItemTableReader:GetItemInfoById(MoneyItemID)
        CurrencyInfoList[#CurrencyInfoList + 1] = {
          ItemID = MoneyItemID,
          bShowAddButton = BarItem.bShowAdd,
          bNeedThousandSep = true
        }
        if MoneyItemInfo and MoneyItemInfo.Icon then
          self.IconLoader:LoadIcon(MoneyItemInfo.Icon, self, self.OnLoadIcon, self.WidgetBP.UMG_RS_CumulativeEarnings[MoneyIconWidgetNames[i]])
        end
      end
    end
    CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
    CurrencyController:SetFeatureKey("House")
  end
end

function c_UMG_RealtySystem_Main:FormatClaimCDRemainTime(Seconds)
  Seconds = math.max(math.floor(Seconds or 0), 0)
  if Seconds >= 60 then
    local Minutes = math.floor(Seconds / 60)
    local RemainSeconds = Seconds % 60
    return string.format("%02d:%02d", Minutes, RemainSeconds)
  end
  return string.format("%02d", Seconds)
end

function c_UMG_RealtySystem_Main:SetCumulativeEarningsGreyState(bShowGrey)
  local CumulativeEarnings = self.WidgetBP and self.WidgetBP.UMG_RS_CumulativeEarnings
  if not CumulativeEarnings then
    return
  end
  if CumulativeEarnings.Panel_Grey then
    CumulativeEarnings.Panel_Grey:SetVisibility(bShowGrey and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if CumulativeEarnings.Panel_Normal then
    CumulativeEarnings.Panel_Normal:SetVisibility(bShowGrey and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_RealtySystem_Main:RegisterIntelIncomeDelegate()
  if self._IntelCenterInfoDelegateID then
    return
  end
  self._IntelCenterInfoDelegateID = self.IntelCenterModule:RegisterIntelCenterInfoDelegate(self, self._OnIntelIncomeChanged)
  self._IntelTimedItemOutputDelegateID = self.IntelCenterModule:RegisterIntelTimedItemOutputDelegate(self, self._OnIntelIncomeChanged)
  self._ClaimIntelIncomeDelegateID = self.IntelCenterModule:RegisterClaimIntelIncomeDelegate(self, self._OnIntelIncomeChanged)
end

function c_UMG_RealtySystem_Main:UnRegisterIntelIncomeDelegate()
  if self._IntelCenterInfoDelegateID then
    self.IntelCenterModule:UnRegisterIntelCenterInfoDelegate(self._IntelCenterInfoDelegateID)
    self._IntelCenterInfoDelegateID = nil
  end
  if self._IntelTimedItemOutputDelegateID then
    self.IntelCenterModule:UnRegisterIntelTimedItemOutputDelegate(self._IntelTimedItemOutputDelegateID)
    self._IntelTimedItemOutputDelegateID = nil
  end
  if self._ClaimIntelIncomeDelegateID then
    self.IntelCenterModule:UnRegisterClaimIntelIncomeDelegate(self._ClaimIntelIncomeDelegateID)
    self._ClaimIntelIncomeDelegateID = nil
  end
end

function c_UMG_RealtySystem_Main:_RequestIntelCenterInfo(bForce)
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    if bForce then
      self.IntelCenterModule:Req_IntelCenterInfo()
    end
    return
  end
  local QueryMinute = math.floor(_SP.GameTimeClockSystem:GetGameServerTimeInSeconds() / 60)
  if bForce or self._IntelIncomeQueryMinute ~= QueryMinute then
    self._IntelIncomeQueryMinute = QueryMinute
    self.IntelCenterModule:Req_IntelCenterInfo()
  end
end

function c_UMG_RealtySystem_Main:_RefreshIntelIncomeData()
  local TotalPerInterval, IntervalMin = self.IntelCenterModule:GetCurrTotalPerTimeUnitIntelOutput()
  self._IntelIncomePerMinute = TotalPerInterval / IntervalMin
  self:_RefreshIntelConversionRate()
end

function c_UMG_RealtySystem_Main:_RefreshIntelConversionRate()
  local ConversionRate = self.HouseModule:GetHouseCoinsToIntelCoinRate()
  local bHasConversionCost = self._IntelIncomePerMinute > 0
  if not bHasConversionCost then
    return
  end
  local MinuteText = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.TextID_PerMinute) or ""
  local RateText = string.format("-%s%s", self.HouseModule:FormatNumber(ConversionRate), MinuteText)
  if self._IntelConversionRateText ~= RateText then
    self.WidgetBP.UMG_RS_CumulativeEarnings.Text_YieldPerUnit_1:SetText(RateText)
    self._IntelConversionRateText = RateText
  end
end

function c_UMG_RealtySystem_Main:_OnIntelIncomeChanged()
  self:_RefreshIntelIncomeData()
  self:RefreshCumulativeEarnings()
end

function c_UMG_RealtySystem_Main:RefreshCumulativeEarnings()
  local TotalIncomePerMinute = self.HouseModule:GetTotalIncomePerMinute()
  local TotalIntelIncomePerMinute = self._IntelIncomePerMinute
  local IncomePerMinuteText = self.HouseModule:FormatNumber(TotalIncomePerMinute)
  local IntelIncomePerMinuteText = self.HouseModule:FormatNumber(TotalIntelIncomePerMinute)
  local MinuteText = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.TextID_PerMinute) or ""
  self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_Text_YieldPerUnit_Text", string.format("+%s%s", IncomePerMinuteText, MinuteText))
  self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_Text_YieldPerUnit_Grey_Text", string.format("+%s%s", IncomePerMinuteText, MinuteText))
  self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_Text_YieldPerUnit_2_Text", string.format("+%s%s", IntelIncomePerMinuteText, MinuteText))
  local TotalIncome = self.HouseModule:GetTotalCurrentIncome()
  local TotalIntelIncome = self.IntelCenterModule:GetTotalPendingIncome()
  if type(TotalIncome) ~= "number" then
    TotalIncome = 0
  end
  if type(TotalIntelIncome) ~= "number" then
    TotalIntelIncome = 0
  end
  local bHasClaimableIncome = TotalIncome > 0 or TotalIntelIncome > 0
  local ClaimableStateIndex = 0
  if self.HouseModule:IsInClaimCD() then
    self:SetCumulativeEarningsGreyState(true)
    local SlateColor = self.ReceivedTextColorList[self.EReceivedState.InCD]
    if SlateColor then
      self.WidgetBP.UMG_RS_CumulativeEarnings.Text_State:SetColorAndOpacity(SlateColor)
    end
    local RemainTimeText = self:FormatClaimCDRemainTime(self.HouseModule:GetClaimCDRemainSeconds())
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_CumulativeEarnings_Text_State_Text", self.HouseModule.SubModuleConfig.ClientValidationText.IncomeClaimCDState, nil, RemainTimeText)
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_RedDot_Claim_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_Img_Bar_Full_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_Text_CumulativeEarnings_Text", self.HouseModule:FormatNumber(TotalIncome))
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_Text_CumulativeEarnings_1_Text", self.HouseModule:FormatNumber(TotalIntelIncome))
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_Sw_Tag_ActiveWidgetIndex", ClaimableStateIndex)
    return
  end
  ClaimableStateIndex = bHasClaimableIncome and 1 or 0
  self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_Sw_Tag_ActiveWidgetIndex", ClaimableStateIndex)
  self:SetCumulativeEarningsGreyState(TotalIncomePerMinute <= 0)
  local bIsIncomeFull = 1 == self.IncomePercent
  local ColorKey = bIsIncomeFull and self.EReceivedState.Full or self.EReceivedState.Received
  local SlateColor = self.ReceivedTextColorList[ColorKey]
  if SlateColor then
    self.WidgetBP.UMG_RS_CumulativeEarnings.Text_State:SetColorAndOpacity(SlateColor)
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_CumulativeEarnings_Text_State_Text", bIsIncomeFull and 1920100022 or 1920100106)
  self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_RedDot_Claim_Visibility", bIsIncomeFull and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_Img_Bar_Full_Visibility", bIsIncomeFull and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_Text_CumulativeEarnings_Text", self.HouseModule:FormatNumber(TotalIncome))
  self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_Text_CumulativeEarnings_1_Text", self.HouseModule:FormatNumber(TotalIntelIncome))
end

function c_UMG_RealtySystem_Main:RefreshEarningsProgressBar()
  self:RefreshHouseCoinIncomeProgressBar()
  self:RefreshIntelIncomeProgressBar()
  self:RefreshCumulativeEarnings()
end

function c_UMG_RealtySystem_Main:ResetEarningsProgressBar()
  self.IncomePercent = 0
  self.IntelIncomePercent = 0
  self.TotalIncome = 0
  self.bPlayedIncomeAni = false
  self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_ProgressBar_CumulativeEarnings_Percent", 0)
  self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_ProgressBar_CumulativeEarnings_Revenue_Percent", 0)
  self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_ProgressBar_IntelligenceIncome_Percent", 0)
  self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_ProgressBar_IntelligenceIncome_Revenue_Percent", 0)
end

function c_UMG_RealtySystem_Main:RefreshHouseCoinIncomeProgressBar()
  local IncomePercent = 0
  local LastIncomeTime = self.HouseModule:GetLastIncomeTime()
  if _SP.GameTimeClockSystem:IsServerTimeValid() then
    local CurrTimeStamp = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    if LastIncomeTime > 0 then
      local DiffTimeStamp = CurrTimeStamp - LastIncomeTime
      local IncomeAccLimitTime = self.HouseModule:GetIncomeAccLimitTime()
      IncomePercent = math.max(math.min(DiffTimeStamp / IncomeAccLimitTime, 1), 0)
    end
  end
  if IncomePercent ~= self.IncomePercent then
    self.IncomePercent = IncomePercent
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_ProgressBar_CumulativeEarnings_Percent", IncomePercent)
  end
  if IncomePercent >= 1 then
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_ProgressBar_CumulativeEarnings_Revenue_Percent", 0)
  elseif IncomePercent > 0 and IncomePercent < 1 then
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_ProgressBar_CumulativeEarnings_Revenue_Percent", IncomePercent)
  else
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_ProgressBar_CumulativeEarnings_Revenue_Percent", 0)
  end
  local TotalIncome = self.HouseModule:GetTotalCurrentIncome()
  if self.TotalIncome ~= TotalIncome then
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_ProgressBar_CumulativeEarnings_Revenue_Percent", self.IncomePercent)
    local TotalIncomeText = self.HouseModule:FormatNumber(TotalIncome)
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_Text_CumulativeEarnings_Text", TotalIncomeText)
    self.TotalIncome = TotalIncome
  end
end

function c_UMG_RealtySystem_Main:RefreshIntelIncomeProgressBar()
  local bHasConversionCost = self._IntelIncomePerMinute > 0
  if bHasConversionCost then
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_ProgressBar_IntelligenceIncome_Percent", 1)
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_ProgressBar_IntelligenceIncome_Revenue_Percent", 1)
  else
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_ProgressBar_IntelligenceIncome_Percent", 0)
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_ProgressBar_IntelligenceIncome_Revenue_Percent", 0)
  end
  local TotalIntelIncome = self.IntelCenterModule:GetTotalPendingIncome()
  if self.TotalIntelIncome ~= TotalIntelIncome then
    local TotalIntelIncomeText = self.HouseModule:FormatNumber(TotalIntelIncome)
    self:SetWidgetLuaBindingValue("UMG_RS_CumulativeEarnings_Text_CumulativeEarnings_1_Text", TotalIntelIncomeText)
    self.TotalIntelIncome = TotalIntelIncome
  end
end

function c_UMG_RealtySystem_Main:RefreshLevelIcon()
  if self.HouseModule then
    local CurrGrade = self.HouseModule:GetCurrentGrade()
    local CurrExp = self.HouseModule:GetCurrentExp()
    local CurrMaxExp = self.HouseModule:GetCurrentMaxExp()
    local GradePercent = 0
    if CurrExp and CurrMaxExp > 0 then
      GradePercent = math.min(CurrExp / CurrMaxExp, 1)
    end
    local ImageMaterial = self.WidgetBP.UMG_RS_ManagementLevel.Img_Bar_Fill:GetDynamicMaterial()
    local MaxManagementGrade = self.RealtyMainUI:GetMaxManagementGrade()
    if ImageMaterial then
      ImageMaterial:SetScalarParameterValue("Percent", GradePercent)
    end
    local bCanUpgrade = 1 == GradePercent and CurrGrade ~= MaxManagementGrade
    self:SetWidgetLuaBindingValue("UMG_RS_ManagementLevel_Text_Level_Text", CurrGrade)
    self:SetWidgetLuaBindingValue("UMG_RS_ManagementLevel_InputPrompt_Upgrade_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_ManagementLevel_UMG_Common_Rule_Cell_Text_Info_Text", 1910000212)
    local bIsCanUpAnimPlaying = self.WidgetBP.UMG_RS_ManagementLevel:IsAnimationPlaying(self.WidgetBP.UMG_RS_ManagementLevel.CanUp)
    if bCanUpgrade then
      if not bIsCanUpAnimPlaying then
        self.WidgetBP.UMG_RS_ManagementLevel:PlayAnimation(self.WidgetBP.UMG_RS_ManagementLevel.CanUp, 0, 0)
      end
    elseif bIsCanUpAnimPlaying then
      self.WidgetBP.UMG_RS_ManagementLevel:StopAnimation(self.WidgetBP.UMG_RS_ManagementLevel.CanUp)
    end
  end
end

function c_UMG_RealtySystem_Main:RefreshTopRightDispatchPanel()
  local DispatchStateCountMap, _ = self.RealtyMainUI:GetDispatchStateCount()
  local DispatchLimit = self.RealtyMainUI:GetDispatchLimit()
  local DispatchRewardCount = DispatchStateCountMap[_SP.CommonEnumType.HouseDispatchTypeEnum.Reward] or 0
  local DispatchCount = self.HouseModule:GetCurrentDispatchCount()
  local bCanClaimReward = DispatchRewardCount > 0
  self:SetWidgetLuaBindingValue("UMG_RS_Btn_Deploy_Overlay_ClaimableTips_Visibility", bCanClaimReward and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local DispatchCountText = bCanClaimReward and DispatchStateCountMap[_SP.CommonEnumType.HouseDispatchTypeEnum.Reward] or string.format("%d/%d", DispatchCount or 0, self.HouseModule:GetCurrentHouseCount())
  self:SetWidgetLuaBindingValue("UMG_RS_Btn_Deploy_Text_Deploy_Text", DispatchCountText)
  self:SetWidgetLuaBindingValue("UMG_RS_Btn_Deploy_WidgetSwitcher_ActiveWidgetIndex", bCanClaimReward and 1 or 0)
end

function c_UMG_RealtySystem_Main:RefreshTargetGroupRewardResponse(TargetInfo)
  if self.QuestItemListHandle then
    self.QuestItemListHandle:RefreshTargetRewardAniPanel(TargetInfo)
  end
end

function c_UMG_RealtySystem_Main:RefreshHouseIcon(ZoneID, ByClick)
  local HouseZoneData = self.RealtyMainUI:GetHouseZoneData(ZoneID) or {}
  local HouseType2BlockIDMap = HouseZoneData.HouseType2BlockIDMap or {}
  local DynamicHouseWidgetPanelInfo = self.RealtyMainUI:GetDynamicHouseWidgetPanelInfo() or {}
  if true == ByClick then
    self.RealtyMainUI:ClearBlockControllerIDTable()
  end
  for _, HouseType in pairs(_SP.DataManager.DataEnumTypeConfig.HouseType) do
    local BlockIDList = HouseType2BlockIDMap[HouseType] or {}
    local ControllerIDList = self.HouseIconControllerIDList[HouseType] or {}
    for Index, BlockID in ipairs(BlockIDList) do
      local ControllerID = ControllerIDList[Index]
      if ControllerID then
        local IconController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
        if IconController then
          IconController:SetBasicInfo({BlockID = BlockID, ByClick = ByClick})
          IconController:RefreshUI()
        end
      else
        local WidgetInfo = DynamicHouseWidgetPanelInfo[HouseType]
        if WidgetInfo then
          local UILoadHandle = self.UILoadHandleTable[WidgetInfo.WidgetName]
          if UILoadHandle then
            UILoadHandle:CreateWidget({BlockID = BlockID, ByClick = ByClick})
          end
        end
      end
    end
  end
  for _, HouseType in pairs(_SP.DataManager.DataEnumTypeConfig.HouseType) do
    local ControllerIDList = self.HouseIconControllerIDList[HouseType] or {}
    local BlockIDList = HouseType2BlockIDMap[HouseType] or {}
    local ValidBlockCount = _SP.SPUtil.CountTableNum(BlockIDList)
    for Index, ControllerID in ipairs(ControllerIDList) do
      if Index > ValidBlockCount then
        local IconWidgetBP = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
        if IconWidgetBP then
          IconWidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      end
    end
  end
end

function c_UMG_RealtySystem_Main:OnDynamicHouseIconCreated(ControllerIDList, Params, HouseType)
  if not self.WidgetBP then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Main:OnDynamicHouseIconCreated - WidgetBP is nil, widget may be destroyed")
    return
  end
  local CP_Legend = self.WidgetBP.CP_Legend
  if not CP_Legend then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Main:OnDynamicHouseIconCreated - CP_Legend is nil")
    return
  end
  local ControllerID = ControllerIDList[1]
  if not self.HouseIconControllerIDList[HouseType] then
    self.HouseIconControllerIDList[HouseType] = {}
  end
  table.insert(self.HouseIconControllerIDList[HouseType], ControllerID)
  local Controller = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if not Controller then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Main:OnDynamicHouseIconCreated - Controller is nil for ControllerID: %s", ControllerID)
    return
  end
  local WidgetBP = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
  if not WidgetBP then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Main:OnDynamicHouseIconCreated - WidgetBP is nil for ControllerID: %s", ControllerID)
    return
  end
  Controller:SetBasicInfo(Params)
  _SP.UIUtil.AddChildToPanel(CP_Legend, self.WidgetBP, self.ControllerID, WidgetBP, ControllerID)
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Controller:RefreshUI()
end

function c_UMG_RealtySystem_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ParentSubModule:ExitMain()
end

function c_UMG_RealtySystem_Main:BindEvent_UMG_RS_Reward_Btn_Reward_OnClicked()
  self.HouseModule:Req_FinishTargetGroup()
end

function c_UMG_RealtySystem_Main:BindEvent_UMG_RS_ManagementLevel_Btn_Upgrade_OnClicked()
  if self.HouseModule then
    self.HouseModule:Req_GradeUp()
  end
end

function c_UMG_RealtySystem_Main:BindEvent_UMG_RS_ManagementLevel_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  local FeatureInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatureInfoModule then
    FeatureInfoModule:ShowFeatureInfo("RealtyShop")
  end
end

function c_UMG_RealtySystem_Main:BindEvent_UMG_RS_CumulativeEarnings_Btn_Claim_OnClicked()
  self.RealtyMainUI:Req_ClaimAllIncome()
end

function c_UMG_RealtySystem_Main:BindEvent_UMG_RS_Btn_Deploy_Btn_Click_OnClicked()
  local DispatchStateCountMap = self.RealtyMainUI:GetDispatchStateCount()
  local RewardCount = DispatchStateCountMap[_SP.CommonEnumType.HouseDispatchTypeEnum.Reward] or 0
  if RewardCount > 0 then
    if self._bBatchClaimRequesting then
      return
    end
    self._bBatchClaimRequesting = true
    self.HouseModule:Req_BatchClaimDispatchReward()
  else
    self.ParentSubModule:OpenPatrolOverviewUI()
  end
end

function c_UMG_RealtySystem_Main:BindEvent_UMG_RS_SwitchBtn_Btn_Switch_OnClicked()
  self.ViewModel:OpenWidget("UMG_RealtySystem_SwitchArea")
end

function c_UMG_RealtySystem_Main:GetRegionMapID(MapID)
  local WorldID = 100
  if self.P_MapData ~= nil then
    local MapData = self.P_MapData[MapID]
    WorldID = MapData and MapData.WorldID
  end
  return WorldID
end

function c_UMG_RealtySystem_Main:IsHouseIconHovered()
  local bIsHouseIconHovered, HoveredControllerID = false, 0
  local CurrZoneID = self.RealtyMainUI:GetCurrentZoneIDByAreaIndex()
  if CurrZoneID then
    local HouseZoneData = self.RealtyMainUI:GetHouseZoneData(CurrZoneID) or {}
    local HouseType2BlockIDMap = HouseZoneData.HouseType2BlockIDMap or {}
    for _, HouseType in pairs(_SP.DataManager.DataEnumTypeConfig.HouseType) do
      local ControllerIDList = self.HouseIconControllerIDList[HouseType] or {}
      local BlockIDList = HouseType2BlockIDMap[HouseType] or {}
      local BlockIDCount = _SP.SPUtil.CountTableNum(BlockIDList)
      for Index, ControllerID in ipairs(ControllerIDList) do
        if Index <= BlockIDCount then
          local IconWidgetBP = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
          if IconWidgetBP and (IconWidgetBP.Btn_Click:IsHovered() or IconWidgetBP:IsHovered()) then
            bIsHouseIconHovered = true
            HoveredControllerID = ControllerID
            break
          end
        end
      end
    end
  end
  return bIsHouseIconHovered, HoveredControllerID
end

function c_UMG_RealtySystem_Main:GetFocusBlockID()
  local _, HoveredControllerID = self:IsHouseIconHovered()
  local FocusBlockID
  local HouseIconNavMap = self.RealtyMainUI:GetHouseIconNavMap()
  local BlockID2ControllerIDTable = self.RealtyMainUI:GetBlockControllerIDTable()
  for BlockID, ControllerID in pairs(BlockID2ControllerIDTable) do
    if ControllerID == HoveredControllerID then
      FocusBlockID = BlockID
      break
    end
  end
  return FocusBlockID, HoveredControllerID
end

function c_UMG_RealtySystem_Main:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:OnEnterGamepadOperation()
  else
    self:OnRemoveGamepadOperation()
  end
end

function c_UMG_RealtySystem_Main:OnEnterGamepadOperation()
  self:SetWidgetLuaBindingValue("SW_State_ActiveWidgetIndex", 1)
end

function c_UMG_RealtySystem_Main:OnRemoveGamepadOperation()
  self:SetWidgetLuaBindingValue("SW_State_ActiveWidgetIndex", 0)
end

function c_UMG_RealtySystem_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_RealtySystem_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if true == bIsTrigger then
    if not _SP.SPUtil.TableContains(self.ValidInputKeyList, UIInputEvent.NavInputKey) then
      return false
    end
    local HouseIconNavMap = self.RealtyMainUI:GetHouseIconNavMap()
    local FocusBlockID, HoveredControllerID = self:GetFocusBlockID()
    local NextNodeID, CurrNavData = nil, HouseIconNavMap[FocusBlockID or 0]
    if not CurrNavData then
      _SP.Logger.LogWarn("c_UMG_RealtySystem_Main \228\184\141\229\173\152\229\156\168\232\129\154\231\132\166\231\154\132\230\136\191\228\186\167\229\155\190\230\160\135 \230\136\150 \229\155\190\230\160\135\229\175\188\232\136\170\230\149\176\230\141\174\233\157\158\230\179\149 HoveredControllerID:%s, FocusBlockID:%s", HoveredControllerID, FocusBlockID)
      return false
    end
    _SP.Logger.LogFormat("c_UMG_RealtySystem_Main \229\142\159\231\148\159\232\190\147\229\133\165key:%s", UIInputEvent.NavInputKey)
    if UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Top then
      NextNodeID = CurrNavData.Up
    elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Bottom then
      NextNodeID = CurrNavData.Down
    elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Left then
      NextNodeID = CurrNavData.Left
    elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Right then
      NextNodeID = CurrNavData.Right
    end
    if NextNodeID then
      local BlockID2ControllerIDTable = self.RealtyMainUI:GetBlockControllerIDTable()
      _SP.Logger.LogFormat("c_UMG_RealtySystem_Main FocusBlockID:%s NextNodeID:%s", FocusBlockID, NextNodeID)
      local NextControllerID = BlockID2ControllerIDTable[NextNodeID]
      if NextControllerID then
        local IconWidgetBP = self.ViewModel:GetWidgetBlueprintObjectByID(NextControllerID)
        if IconWidgetBP then
          if self.WidgetBP and self.WidgetBP.CP_Legend then
            _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP.CP_Legend, IconWidgetBP, true)
          end
          _SP.UIManager:SwitchFocus(IconWidgetBP)
          return true
        end
      end
    end
    return false
  end
  return false
end

return c_UMG_RealtySystem_Main

local c_UMG_BigMonthCard_Level = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local SplineOffsetTolerance = 0.1

local function IsFiniteNumber(Value)
  return type(Value) == "number" and Value == Value and Value > -math.huge and Value < math.huge
end

function c_UMG_BigMonthCard_Level:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HighRankLock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Free_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Pay_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
  self.UISystem = self:GetSubModuleSystem("System")
  self.PlayerController = UE.UGameplayStatics.GetPlayerController(self.WidgetBP, 0)
  self.bIsNormalPlaying = false
  self.bIsHighRankPlaying = false
  self.SplineEndMarginX = 4.0
  self:RegisterDelegateEvents()
end

function c_UMG_BigMonthCard_Level:OnUnInitialize()
  self.WidgetBP.SplineWidgetContainer_70:SetFollowSplineEndpointTargets(false)
  self:UnRegisterDelegateEvents()
  self:UnRegisterCoreTickHandle()
  self.PlayerController = nil
end

function c_UMG_BigMonthCard_Level:OnShow()
  self.LastSplineEndOffsetX = nil
  self.LastSplineEndOffsetY = nil
  self.LastTenRewardTargetIndex = nil
  self.WidgetBP.SplineWidgetContainer_70:SetFollowSplineEndpointTargets(true)
  self:RefreshUI()
  self:InitDeviceHandle()
  self:RegisterCoreTickHandle()
end

function c_UMG_BigMonthCard_Level:OnHidden()
  self.WidgetBP.SplineWidgetContainer_70:SetFollowSplineEndpointTargets(false)
  self:UnInitDeviceHandle()
  self:UnRegisterCoreTickHandle()
end

function c_UMG_BigMonthCard_Level:OnInputDeviceChanged(DeviceType)
  if DeviceType == UE.EHardwareDevicePrimaryType.Gamepad and self.LatestFocusIndex then
    self.WidgetBP.UniFallView_Level:BP_SetSelectedItem(self.LatestFocusIndex)
  end
end

function c_UMG_BigMonthCard_Level:InitDeviceHandle()
  if not self.InputDeviceChangedHandle then
    self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  end
end

function c_UMG_BigMonthCard_Level:UnInitDeviceHandle()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_BigMonthCard_Level:RefreshUI()
  self:RefreshTransText()
  self:RefreshLevelList()
  self:RefreshGradeRankAnim()
  self:InitLevelListViewScroll()
  self:JumpToLatestUnlockBigMonthCardLevel()
  self:UpdateTenRewardSplineEnd()
end

function c_UMG_BigMonthCard_Level:RefreshTransText()
  self:SetWidgetLuaBindingLocalizedText("Text_Free_Text", 1010700159)
  self:SetWidgetLuaBindingLocalizedText("Text_Pay_Text", 1010700160)
end

function c_UMG_BigMonthCard_Level:RefreshLevelList()
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo()
  if BigMonthCardInfo then
    local Rewards = BigMonthCardInfo.rewards
    self.WidgetBP.UniFallView_Level:BP_SetListItems(_SP.SPUtil.CountTableNum(Rewards))
  end
end

function c_UMG_BigMonthCard_Level:RefreshGradeRankAnim()
  if not self.bIsNormalPlaying then
    self.WidgetBP.Spine_NormalAdorn:SetAnimation(0, "S1_Loop", true)
    self.bIsNormalPlaying = true
  end
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo()
  local SMC = self.ParentSubModule.SubModuleConfig
  local HighRankLockVis = UE.ESlateVisibility.SelfHitTestInvisible
  if BigMonthCardInfo then
    local Grade = BigMonthCardInfo.grade
    _SP.Logger.LogFormat("c_UMG_BigMonthCard_Level:RefreshGradeRankAnim Grade:%s", tostring(Grade))
    if nil ~= Grade and Grade >= SMC.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PAID then
      if not self.bIsHighRankPlaying then
        self.WidgetBP.Spine_HighRankAdorn_1:SetAnimation(0, "S1_Loop", true)
        self.bIsHighRankPlaying = true
      end
      HighRankLockVis = UE.ESlateVisibility.Collapsed
    end
  end
  self:SetWidgetLuaBindingValue("HighRankLock_Visibility", HighRankLockVis)
end

function c_UMG_BigMonthCard_Level:InitLevelListViewScroll()
  local CurrentItemOffset = self.WidgetBP.UniFallView_Level:GetScrollOffset()
  _SP.Logger.LogFormat("c_UMG_BigMonthCard_Level:InitLevelListViewScroll CurrentItemOffset:%s", CurrentItemOffset)
  self:UpdateTenRewardByScroll()
end

function c_UMG_BigMonthCard_Level:JumpToLatestUnlockBigMonthCardLevel()
  local LatestUnlockBigMonthCardLevel = self.UISystem:GetLatestUnlockBigMonthCardLevel()
  self.WidgetBP.UniFallView_Level:BP_ScrollItemIntoTop(math.max(LatestUnlockBigMonthCardLevel - 1, 0))
end

function c_UMG_BigMonthCard_Level:RegisterDelegateEvents()
  if not self.LevelListViewScrolledHandle then
    self.LevelListViewScrolledHandle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.UniFallView_Level.BP_OnListViewScrolled, self, self.OnLevelListViewScrolled)
  end
  if not self.LevelListFinishedScrollingHandle then
    self.LevelListFinishedScrollingHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Level.BP_OnFinishedScrolling, self, self.OnLevelListFinishedScrolling)
  end
  if self.BigMonthCardModule and not self.OnBigMonthCardGradeChangeBindID then
    self.OnBigMonthCardGradeChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardGradeChangeDelegate(self, self.OnBigMonthCardGradeChange)
  end
end

function c_UMG_BigMonthCard_Level:UnRegisterDelegateEvents()
  if self.LevelListViewScrolledHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LevelListViewScrolledHandle)
    self.LevelListViewScrolledHandle = nil
  end
  if self.LevelListFinishedScrollingHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LevelListFinishedScrollingHandle)
    self.LevelListFinishedScrollingHandle = nil
  end
  if self.BigMonthCardModule and self.OnBigMonthCardGradeChangeBindID then
    self.BigMonthCardModule:UnRegisterBigMonthCardGradeChangeDelegate(self.OnBigMonthCardGradeChangeBindID)
    self.OnBigMonthCardGradeChangeBindID = nil
  end
end

function c_UMG_BigMonthCard_Level:RegisterCoreTickHandle()
  self:UnRegisterCoreTickHandle()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_BigMonthCard_Level:UnRegisterCoreTickHandle()
  if self.OnCoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_BigMonthCard_Level:OnCoreTick(DeltaTime)
  local PlayerController = self.PlayerController
  if not PlayerController then
    PlayerController = UE.UGameplayStatics.GetPlayerController(self.WidgetBP, 0)
    self.PlayerController = PlayerController
  end
  if PlayerController then
    local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(PlayerController)
    local ViewportScale = UE.UWidgetLayoutLibrary.GetViewportScale(PlayerController)
    if ViewportSize and IsFiniteNumber(ViewportScale) and ViewportScale > 0 then
      local bViewportChanged = self.LastViewportSizeX ~= ViewportSize.X or self.LastViewportSizeY ~= ViewportSize.Y or self.LastViewportScale ~= ViewportScale
      if bViewportChanged then
        self.LastViewportSizeX = ViewportSize.X
        self.LastViewportSizeY = ViewportSize.Y
        self.LastViewportScale = ViewportScale
        self.LastTenRewardTargetIndex = nil
        self.bPendingTenRewardUpdate = true
      end
    end
  end
  if self.bPendingTenRewardUpdate then
    self.bPendingTenRewardUpdate = false
    self:UpdateTenRewardByScroll()
  end
  self:UpdateTenRewardSplineEnd()
end

function c_UMG_BigMonthCard_Level:GetNearestHighValueIndex(Index)
  local MaxIndex, TargetIndex = self.WidgetBP.UniFallView_Level:GetListItems() - 1
  if MaxIndex < 4 then
    return nil
  end
  local HighValueRewardIndexList = self.UISystem:GetHighValueRewardIndexList()
  for _, RewardIndex in ipairs(HighValueRewardIndexList) do
    if RewardIndex >= Index + 1 then
      TargetIndex = RewardIndex - 1
      break
    end
  end
  TargetIndex = TargetIndex or math.floor((Index + 5) / 5) * 5 - 1
  return math.min(math.max(TargetIndex, 4), MaxIndex)
end

function c_UMG_BigMonthCard_Level:GetLastVisibleEntryIndex()
  local List = self.WidgetBP.UniFallView_Level
  local MaxIndex = List:GetListItems() - 1
  if MaxIndex < 0 then
    return -1
  end
  local VisibleCount = List:GetItemNumWithoutScroll()
  if not VisibleCount or VisibleCount <= 0 then
    return -1
  end
  local ScrollOffset = List:GetScrollOffset()
  local LastVisibleIndex = math.ceil(ScrollOffset + VisibleCount) - 1
  return math.min(LastVisibleIndex, MaxIndex)
end

function c_UMG_BigMonthCard_Level:GetTenRewardWidgetController()
  local Controller = self.TenRewardWidgetController
  if nil == Controller then
    Controller = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.TenReward)
    if Controller then
      self.TenRewardWidgetController = Controller
    end
  end
  return Controller
end

function c_UMG_BigMonthCard_Level:UpdateTenRewardSplineEnd()
  local List = self.WidgetBP.UniFallView_Level
  local Spline = self.WidgetBP.SplineWidgetContainer_70
  local TenReward = self.WidgetBP.TenReward
  if not (List and List:IsValid() and Spline and Spline:IsValid() and TenReward) or not TenReward:IsValid() then
    return
  end
  local TenRewardDesiredSize = TenReward:GetDesiredSize()
  if not (TenRewardDesiredSize and IsFiniteNumber(TenRewardDesiredSize.X) and IsFiniteNumber(TenRewardDesiredSize.Y)) or TenRewardDesiredSize.X <= 0 or TenRewardDesiredSize.Y <= 0 then
    return
  end
  local SplineGeometry = Spline:GetCachedGeometry()
  local SplineSize = UE.USlateBlueprintLibrary.GetLocalSize(SplineGeometry)
  if not IsFiniteNumber(SplineSize.X) or not IsFiniteNumber(SplineSize.Y) then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Level: invalid spline geometry size")
    return
  end
  if SplineSize.X <= 0 or SplineSize.Y <= 0 then
    return
  end
  local LocalOffsetX = TenRewardDesiredSize.X * 0.5 + self.SplineEndMarginX
  local AbsoluteOrigin = UE.USlateBlueprintLibrary.LocalToAbsolute(SplineGeometry, UE.FVector2D(0, 0))
  local AbsoluteOffset = UE.USlateBlueprintLibrary.LocalToAbsolute(SplineGeometry, UE.FVector2D(LocalOffsetX, 0))
  local bHasScreenOrigin, ScreenOrigin = UE.USPUIFunctionLibrary.GetUMGScreenPosFromScreenSpace_SP(AbsoluteOrigin)
  local bHasScreenOffset, ScreenOffset = UE.USPUIFunctionLibrary.GetUMGScreenPosFromScreenSpace_SP(AbsoluteOffset)
  if not (bHasScreenOrigin and bHasScreenOffset and ScreenOrigin) or not ScreenOffset then
    return
  end
  local SplineEndOffsetX = ScreenOffset.X - ScreenOrigin.X
  local SplineEndOffsetY = ScreenOffset.Y - ScreenOrigin.Y
  if not IsFiniteNumber(SplineEndOffsetX) or not IsFiniteNumber(SplineEndOffsetY) then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Level: invalid spline endpoint offset")
    return
  end
  if self.LastSplineEndOffsetX == nil or nil == self.LastSplineEndOffsetY or math.abs(SplineEndOffsetX - self.LastSplineEndOffsetX) > SplineOffsetTolerance or math.abs(SplineEndOffsetY - self.LastSplineEndOffsetY) > SplineOffsetTolerance then
    Spline:SetSplineEndPosition(List, 1.0, 0.5, SplineEndOffsetX, SplineEndOffsetY)
    self.LastSplineEndOffsetX = SplineEndOffsetX
    self.LastSplineEndOffsetY = SplineEndOffsetY
  end
end

function c_UMG_BigMonthCard_Level:OnLevelListViewScrolled(DelegateID, ItemOffset, DistanceRemaining)
  self.bPendingTenRewardUpdate = true
end

function c_UMG_BigMonthCard_Level:OnLevelListFinishedScrolling()
  self:UpdateLatestFocusEntryIndexByScrollOffset()
end

function c_UMG_BigMonthCard_Level:UpdateTenRewardByScroll()
  local LastVisibleIndex = self:GetLastVisibleEntryIndex()
  if LastVisibleIndex < 0 then
    return
  end
  local TargetOffset = self:GetNearestHighValueIndex(LastVisibleIndex)
  if TargetOffset and TargetOffset ~= self.LastTenRewardTargetIndex then
    local TenRewardWidget = self:GetTenRewardWidgetController()
    if TenRewardWidget then
      TenRewardWidget:RefreshEntryWidget(TargetOffset, nil, true)
      self.LastTenRewardTargetIndex = TargetOffset
    end
  end
end

function c_UMG_BigMonthCard_Level:UpdateLatestFocusEntryIndexByScrollOffset()
  local List = self.WidgetBP.UniFallView_Level
  local ScrollOffset = List:GetScrollOffset()
  local MaxIndex = List:GetListItems() - 1
  local LatestFocusIndex = math.max(math.min(math.ceil(ScrollOffset), MaxIndex), 0)
  self.LatestFocusIndex = LatestFocusIndex
end

function c_UMG_BigMonthCard_Level:OnBigMonthCardGradeChange(OldGrade, NewGrade)
  if OldGrade ~= NewGrade and OldGrade == self.ParentSubModule.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_NONE then
    self.WidgetBP:PlayAnimation(self.WidgetBP.UnLock)
  end
  self:RefreshGradeRankAnim()
end

function c_UMG_BigMonthCard_Level:BindEvent_UniFallView_Level_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
end

function c_UMG_BigMonthCard_Level:BindEvent_UniFallView_Level_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  local bIsVisible = self.WidgetBP.UniFallView_Level:BP_IsItemVisible(Index)
end

function c_UMG_BigMonthCard_Level:BindEvent_UniFallView_Level_BP_OnListInitFinished()
  self.LastTenRewardTargetIndex = nil
  self:UpdateTenRewardByScroll()
  self:UpdateTenRewardSplineEnd()
end

function c_UMG_BigMonthCard_Level:BindEvent_Btn_HighRank_OnClicked()
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo()
  if BigMonthCardInfo then
    local Grade = BigMonthCardInfo.grade
    if Grade and Grade < self.ParentSubModule.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PAID then
      self.UISystem:OpenBigMonthCardBuyUI(1)
    end
  end
end

return c_UMG_BigMonthCard_Level

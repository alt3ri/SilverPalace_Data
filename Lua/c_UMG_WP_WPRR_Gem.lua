local c_UMG_WP_WPRR_Gem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPRR_Gem:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tips_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tips_Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Tips_Text_Tip_Text = ""
  self.WidgetBinding.Text_Continue_Text = ""
  self.WidgetBinding.Text_Continue_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Tips_WidgetSwitcher_Icon_ActiveWidgetIndex = 0
  self:SetWidgetLuaBindingLocalizedText("Tips_Text_Tip_Text", 1910000303)
  self:SetWidgetLuaBindingLocalizedText("Text_Continue_Text", 1910000010)
  self.EProgress = {
    Select = 1,
    SlotAnimation = 2,
    Animation = 3,
    NS_Animation = 4
  }
  self.CurProgress = self.EProgress.Select
  self.DataInfoList = {}
  self.CurSelectEntryIndex = nil
  self.TimeOfMoveNS = 0.33
  self.Timer_MoveNS = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_MoveNS:Bind(self, self.OnMoveNSEnd)
  self.GemDataModule = self:GetOtherSubModule("WantedPosterGemSystem")
  self.PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if self.PlatformUIModule then
    self.HeroGemSlotGroupController = self.PlatformUIModule:GetWidgetController("WantedPoster_HeroGemGroup", self.WidgetBP.HilbertGroup)
  end
  self.bHasSlotAnimation = false
  self.WantedPosterRandomRewardSystem = self:GetSubModuleSystem("WantedPosterRandomReward")
  self.LogicKeyNum = {
    [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_1] = 1,
    [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_2] = 2,
    [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_3] = 3
  }
  self.NumKeyBoardDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_WP_WPRR_Gem:OnUnInitialize()
  self:ClearDataInfoList()
  if self.HeroGemSlotGroupController then
    self.HeroGemSlotGroupController:Release()
    self.HeroGemSlotGroupController = nil
  end
  self:UnRegisterLuaCoreTick()
  if self.NumKeyBoardDelegate then
    self.NumKeyBoardDelegate:RemoveAll()
    self.NumKeyBoardDelegate = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_WP_WPRR_Gem:OnShow()
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_WP_WPRR_Gem:OnHidden()
  self:UnRegisterLuaCoreTick()
end

function c_UMG_WP_WPRR_Gem:Open(Info)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0)
  self:ClearDataInfoList()
  if self.WidgetBP.NS_Fly then
    self.WidgetBP.NS_Fly:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.NS_Fly:DeactivateSystem()
  end
  self.bHasSlotAnimation = false
  self.WidgetBinding.Text_Continue_Visibility = UE.ESlateVisibility.Collapsed
  self.CurSelectEntryIndex = nil
  self.CurProgress = self.EProgress.Select
  self.SlotAnimEnded = true
  for index, GemInfo in pairs(Info.GemList) do
    local DataInfo = {
      ID = GemInfo.gem_id,
      Level = GemInfo.level or self:GetGemLevel(GemInfo.gem_id),
      triggered_bonus = GemInfo.triggered_bonus,
      bonus_level = GemInfo.bonus_level,
      isNew = GemInfo.isNew,
      bIsSelected = false,
      EntryController = nil
    }
    if DataInfo.isNew then
      DataInfo.Level = 0
    end
    local Widget = self.WidgetBP["UMG_GemCard_" .. tostring(index)]
    if not Widget then
      _SP.Logger.LogError("c_UMG_WP_WPRR_Gem:Open Widget is nil pls check", tostring(index))
      return
    end
    Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local EntryController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
    if not EntryController then
      _SP.Logger.LogError("c_UMG_WP_WPRR_Gem:Open EntryController is nil pls check", tostring(index))
      return
    end
    local GemData = {
      GemID = DataInfo.ID,
      GemLevel = DataInfo.Level,
      bIsNew = DataInfo.isNew,
      UpToLevel = DataInfo.Level + 1
    }
    EntryController:SetGemData(GemData, true)
    EntryController:PlayAnimation("Choose_In")
    EntryController:BindCardClickEvent(self, self.SelectEntry, index)
    DataInfo.EntryController = EntryController
    local CardSlotInfo = {
      SlotIndex = index,
      Delegate = self.NumKeyBoardDelegate
    }
    EntryController:SetCardSlot(CardSlotInfo)
    self.DataInfoList[#self.DataInfoList + 1] = DataInfo
  end
  local EmptyMinIndex = #Info.GemList + 1
  for EmptyIndex = 3, EmptyMinIndex, -1 do
    local Widget = self.WidgetBP["UMG_GemCard_" .. tostring(EmptyIndex)]
    if Widget then
      Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_WP_WPRR_Gem:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if not self:CanChooseItem() then
    return
  end
  if UIInputEvent.InputLogicKey and 1 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    local CardIndex = self.LogicKeyNum[UIInputEvent.InputLogicKey]
    if CardIndex then
      self.NumKeyBoardDelegate:Broadcast(CardIndex)
    end
  end
end

function c_UMG_WP_WPRR_Gem:Close()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_WP_WPRR_Gem:GetGemLevel(GemID)
  if self.GemDataModule then
    return self.GemDataModule:GetGemLevel(GemID) or 0
  end
  return 1
end

function c_UMG_WP_WPRR_Gem:ClearDataInfoList()
  self.DataInfoList = {}
end

function c_UMG_WP_WPRR_Gem:CanChooseItem()
  if self.WantedPosterRandomRewardSystem then
    return self.WantedPosterRandomRewardSystem:GetCanChooseItem()
  end
end

function c_UMG_WP_WPRR_Gem:SelectEntry(EntryIndex)
  if not self:CanChooseItem() then
    return
  end
  if self.CurSelectEntryIndex == EntryIndex or self.CurProgress ~= self.EProgress.Select then
    return
  end
  if self.CurSelectEntryIndex then
    local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
    if DataInfo then
      DataInfo.bIsSelected = false
      if DataInfo.EntryController then
        DataInfo.EntryController:SetIsSelected(false)
      end
    end
  end
  self.CurSelectEntryIndex = EntryIndex
  if self.CurSelectEntryIndex then
    local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
    if DataInfo then
      DataInfo.bIsSelected = true
      if DataInfo.EntryController then
        DataInfo.EntryController:SetIsSelected(true)
      end
      if self.HeroGemSlotGroupController then
        self.HeroGemSlotGroupController:SetGemPreviewByGemID(DataInfo.ID)
      end
    end
    self.ParentSubModule:SetConfirmButtonDisable(false)
  else
    self.ParentSubModule:SetConfirmButtonDisable(true)
  end
end

function c_UMG_WP_WPRR_Gem:GetCurSelectDataID()
  if not self.CurSelectEntryIndex then
    return nil
  end
  local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
  if DataInfo then
    return DataInfo.ID
  end
end

function c_UMG_WP_WPRR_Gem:GetCurSelectEntryController()
  if self.CurSelectEntryIndex then
    local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
    if DataInfo then
      return DataInfo.EntryController
    end
  end
  return nil
end

function c_UMG_WP_WPRR_Gem:BindEvent_Btn_Continue_OnClicked()
  if self.CurProgress ~= self.EProgress.SlotAnimation then
    _SP.Logger.LogWarn("c_UMG_WP_WPRR_Gem:BindEvent_Btn_Continue_OnClicked self.CurProgress ~= self.EProgress.SlotAnimation self.CurProgress:%s", tostring(self.CurProgress))
    return
  end
  if self.bHasSlotAnimation and not self.SlotAnimEnded then
    return
  end
  local EntryController = self:GetCurSelectEntryController()
  if EntryController and EntryController:TryStopSlotAnimation() then
    _SP.Logger.LogWarn("c_UMG_WP_WPRR_Gem:BindEvent_Btn_Continue_OnClicked BonousAnimIsPlaying")
    return
  end
  self.CurProgress = self.EProgress.NS_Animation
  self:PlayNsAnimation()
end

function c_UMG_WP_WPRR_Gem:OnReceivedResult()
  if self.CurProgress ~= self.EProgress.Select then
    return
  end
  self.CurProgress = self.EProgress.Animation
  self.SlotAnimEnded = true
  local CurSelectEntryController = self:GetCurSelectEntryController()
  if not CurSelectEntryController then
    self.WantedPosterRandomRewardSystem:OnDelayEventEnd()
    return
  end
  self.ParentSubModule:HideButton()
  self.bHasSlotAnimation = false
  if self.CurSelectEntryIndex then
    local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
    if DataInfo.triggered_bonus and DataInfo.bonus_level and DataInfo.EntryController then
      self.bHasSlotAnimation = true
    end
  end
  if not self.bHasSlotAnimation then
    if 1 == self.CurSelectEntryIndex then
      self:PlayAnimation("Get_L_NoSlot")
    elseif 2 == self.CurSelectEntryIndex then
      self:PlayAnimation("Get_M_NoSlot")
    elseif 3 == self.CurSelectEntryIndex then
      self:PlayAnimation("Get_R_NoSlot")
    end
  elseif 1 == self.CurSelectEntryIndex then
    self:PlayAnimation("Get_L")
  elseif 2 == self.CurSelectEntryIndex then
    self:PlayAnimation("Get_M")
  elseif 3 == self.CurSelectEntryIndex then
    self:PlayAnimation("Get_R")
  end
  local SelectToNavID = self.CurSelectEntryIndex
  if SelectToNavID and SelectToNavID > 0 and SelectToNavID <= 3 then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.CurSelectEntryIndex)
  end
  for index, DataInfo in pairs(self.DataInfoList) do
    if index ~= self.CurSelectEntryIndex and DataInfo.EntryController and DataInfo.EntryController.WidgetBP then
      DataInfo.EntryController.WidgetBP:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    end
  end
  CurSelectEntryController:ResetFlipCardShow()
  CurSelectEntryController:PlayAnimation("Get_In", true, self, self.Get_In_OnAnimationEnd)
end

function c_UMG_WP_WPRR_Gem:Get_In_OnAnimationEnd()
  _SP.Logger.Log(" RandomReward_Check Get_In_OnAnimationEnd Call Success")
  if not self.bHasSlotAnimation then
    self:PlayNsAnimation()
    return
  end
  self:OnMoveAnimationEnd()
end

function c_UMG_WP_WPRR_Gem:OnMoveAnimationEnd()
  if self.CurSelectEntryIndex then
    local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
    if DataInfo.triggered_bonus and DataInfo.bonus_level and DataInfo.EntryController then
      self:PlaySlotAnimation(DataInfo.bonus_level)
      self.WidgetBinding.Text_Continue_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    end
  end
end

function c_UMG_WP_WPRR_Gem:PlaySlotAnimation(InSlotLevel)
  local CardController = self:GetCurSelectEntryController()
  if not CardController then
    return
  end
  self.CurProgress = self.EProgress.SlotAnimation
  self.SlotAnimEnded = false
  CardController:PlaySlotAnimation(InSlotLevel, self, self.OnSlotAnimationEnd)
  self.WidgetBinding.Btn_Continue_Visibility = UE.ESlateVisibility.Visible
end

function c_UMG_WP_WPRR_Gem:OnSlotAnimationEnd()
  self.SlotAnimEnded = true
end

function c_UMG_WP_WPRR_Gem:PlayNsAnimation()
  local CardController = self:GetCurSelectEntryController()
  if not (CardController and CardController.WidgetBP.Overlay_Center and self.WidgetBP.NS_Fly) or not self.HeroGemSlotGroupController then
    _SP.Logger.LogError("c_UMG_WP_WPRR_Gem:PlayNsAnimation CardController CheckFailed")
    return
  end
  local TargetWidget = self.HeroGemSlotGroupController:GetCurSelectEntryOverlayCenter()
  if not TargetWidget then
    _SP.Logger.LogError("c_UMG_WP_WPRR_Gem:PlayNsAnimation No TargetWidget")
    return
  end
  local CardRet, CardStartPos, CardEndPos = UE.UUWidgetExtensionHelper.GetUserWidgetShowInScreen(CardController.WidgetBP.Overlay_Center, nil, nil)
  local Ret, NsStartPos = UE.USPUIFunctionLibrary.GetWidgetLocalPosFromScreen(self.WidgetBP.CanvasPanel_Main, CardStartPos)
  self.NsStartPos = NsStartPos
  local CardRet, TargetStartPos, TargetEndPos = UE.UUWidgetExtensionHelper.GetUserWidgetShowInScreen(TargetWidget, nil, nil)
  local Ret2, NsTargetPos = UE.USPUIFunctionLibrary.GetWidgetLocalPosFromScreen(self.WidgetBP.CanvasPanel_Main, TargetStartPos)
  self.NsTargetPos = NsTargetPos
  UE.USPUIFunctionLibrary.SetCanvasSlotPosition(self.WidgetBP.NS_Fly, self.NsStartPos.X, self.NsStartPos.Y)
  self.WidgetBinding.Text_Continue_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_Continue_Visibility = UE.ESlateVisibility.Collapsed
  self:PlayAnimation("Get_Out")
  self.HeroGemSlotGroupController:PlayGetOutAnimation()
  CardController:PlayAnimation("Get_Out", true, self, self.OnCard_Get_Out_OnAnimationEnd)
end

function c_UMG_WP_WPRR_Gem:RegisterLuaCoreTick()
  self:UnRegisterLuaCoreTick()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
end

function c_UMG_WP_WPRR_Gem:UnRegisterLuaCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_WP_WPRR_Gem:OnCoreTick(DeltaTime)
  self.Timer_MoveNS:TickEvent(DeltaTime)
  self:UpdateNSPos()
end

function c_UMG_WP_WPRR_Gem:UpdateNSPos()
  if not (self.WidgetBP.NS_Fly and self.NsStartPos) or not self.NsTargetPos then
    return
  end
  local Percent = self.Timer_MoveNS:GetTimerPercent()
  local YPercent = Percent
  if self.WidgetBP.Curve_NS_Fly then
    YPercent = self.WidgetBP.Curve_NS_Fly:GetFloatValue(Percent)
  end
  local X = UE.UKismetMathLibrary.Lerp(self.NsStartPos.X, self.NsTargetPos.X, Percent)
  local Y = UE.UKismetMathLibrary.Lerp(self.NsStartPos.Y, self.NsTargetPos.Y, YPercent)
  UE.USPUIFunctionLibrary.SetCanvasSlotPosition(self.WidgetBP.NS_Fly, X, Y)
end

function c_UMG_WP_WPRR_Gem:OnMoveNSEnd()
  self:UnRegisterLuaCoreTick()
  if self.WidgetBP.NS_Fly then
    self.WidgetBP.NS_Fly:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.NS_Fly:DeactivateSystem()
  end
end

function c_UMG_WP_WPRR_Gem:Get_Out_OnAnimationEnd()
  if self.WidgetBP.NS_Fly then
    self.WidgetBP.NS_Fly:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.Timer_MoveNS:Start(false, self.TimeOfMoveNS)
  self:RegisterLuaCoreTick()
end

function c_UMG_WP_WPRR_Gem:OnCard_Get_Out_OnAnimationEnd()
  _SP.Logger.Log(" RandomReward_Check OnCard_Get_Out_OnAnimationEnd CallSuccess")
  self.WantedPosterRandomRewardSystem:OnDelayEventEnd()
end

function c_UMG_WP_WPRR_Gem:OnInputDeviceChanged(InputDeviceType)
  for _, DataInfo in pairs(self.DataInfoList) do
    local CardController = DataInfo.EntryController
    if CardController then
      CardController:OnInputDeviceChanged(InputDeviceType)
    end
  end
end

return c_UMG_WP_WPRR_Gem

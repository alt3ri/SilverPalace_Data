local c_UMG_WP_WPRR_Relic = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPRR_Relic:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tips_Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tips_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.WidgetBinding.Tips_Text_Tip_Text = ""
  self.WidgetBinding.Tips_WidgetSwitcher_Icon_ActiveWidgetIndex = 2
  self:SetWidgetLuaBindingLocalizedText("Tips_Text_Tip_Text", 1910000013)
  self.EProgress = {Select = 1, Animation = 2}
  self.CurProgress = self.EProgress.Select
  self.DataInfoList = {}
  self.CurSelectEntryIndex = nil
  self.PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  self.WantedPosterRandomRewardSystem = self:GetSubModuleSystem("WantedPosterRandomReward")
  self.LogicKeyNum = {
    [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_1] = 1,
    [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_2] = 2,
    [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_3] = 3
  }
  self.NumKeyBoardDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_WP_WPRR_Relic:OnUnInitialize()
  self:ClearDataInfoList()
  if self.NumKeyBoardDelegate then
    self.NumKeyBoardDelegate:RemoveAll()
    self.NumKeyBoardDelegate = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_WP_WPRR_Relic:OnShow()
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_WP_WPRR_Relic:OnHidden()
end

function c_UMG_WP_WPRR_Relic:Open(Info)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0)
  self:ClearDataInfoList()
  self.CurSelectEntryIndex = nil
  self.CurProgress = self.EProgress.Select
  local CurDataIDList = Info.AwardIDList or {}
  for index, DataID in pairs(CurDataIDList) do
    local DataInfo = {ID = DataID, bIsSelected = false}
    local Widget = self.WidgetBP["BenedictionCard_0" .. tostring(index)]
    if Widget and self.PlatformUIModule then
      local EntryController = self.PlatformUIModule:GetWidgetController("WantedPoster_RelicCard", Widget, DataID)
      if EntryController then
        EntryController:BindCardClickEvent(self, self.SelectEntry, index)
        EntryController:PlayAnimation("Choose_In")
        local SlotInfo = {
          SlotIndex = index,
          Delegate = self.NumKeyBoardDelegate
        }
        EntryController:SetCardSlotInfo(SlotInfo)
        DataInfo.EntryController = EntryController
      end
    end
    self.DataInfoList[#self.DataInfoList + 1] = DataInfo
  end
  local EmptyMinIndex = #CurDataIDList + 1
  for EmptyIndex = 3, EmptyMinIndex, -1 do
    local Widget = self.WidgetBP["BenedictionCard_0" .. tostring(EmptyIndex)]
    if Widget then
      Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self:SelectEntry(nil)
end

function c_UMG_WP_WPRR_Relic:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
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

function c_UMG_WP_WPRR_Relic:Close()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_WP_WPRR_Relic:ClearDataInfoList()
  for _, DataInfo in pairs(self.DataInfoList) do
    if DataInfo.EntryController then
      DataInfo.EntryController:Release()
      DataInfo.EntryController = nil
    end
  end
  self.DataInfoList = {}
end

function c_UMG_WP_WPRR_Relic:CanChooseItem()
  if self.WantedPosterRandomRewardSystem then
    return self.WantedPosterRandomRewardSystem:GetCanChooseItem()
  else
    _SP.Logger.LogError("c_UMG_WP_WPRR_Relic:CanChooseItem self.WantedPosterRandomRewardSystem is nil pls check")
    return false
  end
end

function c_UMG_WP_WPRR_Relic:SelectEntry(EntryIndex)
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

function c_UMG_WP_WPRR_Relic:GetCurSelectDataID()
  if not self.CurSelectEntryIndex then
    return nil
  end
  local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
  if DataInfo then
    return DataInfo.ID
  end
end

function c_UMG_WP_WPRR_Relic:GetCurSelectEntryController()
  if self.CurSelectEntryIndex then
    local DataInfo = self.DataInfoList[self.CurSelectEntryIndex]
    if DataInfo then
      return DataInfo.EntryController
    end
  end
  return nil
end

function c_UMG_WP_WPRR_Relic:OnReceivedResult()
  if self.CurProgress ~= self.EProgress.Select then
    return
  end
  self.CurProgress = self.EProgress.Animation
  local CurSelectEntryController = self:GetCurSelectEntryController()
  if not CurSelectEntryController then
    self.WantedPosterRandomRewardSystem:OnDelayEventEnd()
    return
  end
  self.ParentSubModule:HideButton()
  local Args = {
    WidgetBP = CurSelectEntryController.WidgetBP,
    AnimationName = "Get_In",
    LuaObject = self,
    Callback = self.Get_In_OnAnimationEnd
  }
  if 1 == self.CurSelectEntryIndex then
    self:PlayAnimation("Get_L")
  elseif 2 == self.CurSelectEntryIndex then
    self:PlayAnimation("Get_M")
  elseif 3 == self.CurSelectEntryIndex then
    self:PlayAnimation("Get_R")
  end
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
  local SelectToNavID = self.CurSelectEntryIndex
  if SelectToNavID and SelectToNavID > 0 and SelectToNavID <= 3 then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.CurSelectEntryIndex)
  end
  if not self.DataInfoList[self.CurSelectEntryIndex] then
    _SP.Logger.LogError("c_UMG_WP_WPRR_Bless:OnReceivedResult DataInfoList[CurSelectEntryIndex] is nil pls check")
    return
  end
  if not self.DataInfoList[self.CurSelectEntryIndex].EntryController then
    _SP.Logger.LogError("c_UMG_WP_WPRR_Bless:OnReceivedResult DataInfoList.EntryController is nil pls check")
    return
  end
  local EntryController = self.DataInfoList[self.CurSelectEntryIndex].EntryController
  EntryController:ResetCardShow()
end

function c_UMG_WP_WPRR_Relic:Get_In_OnAnimationEnd()
  self.WantedPosterRandomRewardSystem:OnDelayEventEnd()
end

function c_UMG_WP_WPRR_Relic:OnInputDeviceChanged(InputDeviceType)
  for _, DataInfo in pairs(self.DataInfoList) do
    local GemCardController = DataInfo.EntryController
    if GemCardController then
      GemCardController:OnInputDeviceChanged(InputDeviceType)
    end
  end
end

return c_UMG_WP_WPRR_Relic

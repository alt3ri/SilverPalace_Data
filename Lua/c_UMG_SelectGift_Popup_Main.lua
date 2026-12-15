local c_UMG_SelectGift_Popup_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SelectGift_Popup_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Receive_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Receive_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_List_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Receive_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Receive_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main:OnInitialize() PlayerDetailDataModule is nil")
    return
  end
  self.SelectGiftSystem = self.ParentSubModule:GetSubModuleSystem("SelectGift")
  if not self.SelectGiftSystem then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main:OnInitialize() SelectGiftSystem is nil")
    return
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.BagItemChangedHandle = self.PlayerDetailDataModule:RegisterOnBagItemChanged(self, self.FinishSelectGift)
  self:ResetParam()
end

function c_UMG_SelectGift_Popup_Main:OnUnInitialize()
  if self.BagItemChangedHandle then
    self.PlayerDetailDataModule:UnRegisterOnBagItemChanged(self.BagItemChangedHandle)
    self.BagItemChangedHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_SelectGift_Popup_Main:OnShow()
  self:UpdateSystemText()
  self:UpdateSelectGiftUIInfo()
end

function c_UMG_SelectGift_Popup_Main:OnHidden()
  self:ResetParam()
end

function c_UMG_SelectGift_Popup_Main:SetGiftItemParam(SelectGiftParam)
  self.SelectGiftParam = SelectGiftParam
  if not self.SelectGiftParam then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main:SetGiftItemParam SelectGiftParam Is Nil")
    return
  end
  self.SelectGiftRealIDList = {}
  if self.SelectGiftParam.ItemList then
    for _, ItemData in ipairs(self.SelectGiftParam.ItemList) do
      self.SelectGiftRealIDList[#self.SelectGiftRealIDList + 1] = ItemData.ItemID
    end
  end
end

function c_UMG_SelectGift_Popup_Main:ResetParam()
  self.SelectGiftIndex = 0
  self.SelectGiftRealIDList = {}
  self.EntryControllerIDMap = {}
  self.SelectGiftParam = {}
  self:SetWidgetLuaBindingLocalizedText("Btn_Receive_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Btn_Receive_Text_Info_Text", 1010700189)
end

function c_UMG_SelectGift_Popup_Main:OnLoadTitleIcon(Texture)
  if not Texture then
    return
  end
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetIcon(Texture)
end

function c_UMG_SelectGift_Popup_Main:BindEvent_UniFallView_Weapon_BP_OnEntryReleased()
end

function c_UMG_SelectGift_Popup_Main:BindEvent_UniFallView_Weapon_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryWidgetControllerID)
  if not EntryController then
    return
  end
  self.EntryControllerIDMap[Index] = EntryWidgetControllerID
end

function c_UMG_SelectGift_Popup_Main:BindEvent_UniFallView_Weapon_BP_OnListInitFinished()
end

function c_UMG_SelectGift_Popup_Main:BindEvent_UniFallView_Character_BP_OnEntryReleased()
end

function c_UMG_SelectGift_Popup_Main:BindEvent_UniFallView_Character_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryWidgetControllerID)
  if not EntryController then
    return
  end
  self.EntryControllerIDMap[Index] = EntryWidgetControllerID
end

function c_UMG_SelectGift_Popup_Main:BindEvent_UniFallView_Character_BP_OnListInitFinished()
end

function c_UMG_SelectGift_Popup_Main:Common_In_OnAnimationEnd()
end

function c_UMG_SelectGift_Popup_Main:UpdateSystemText()
  if self.SelectGiftParam.ExternalSelection == true and type(self.SelectGiftParam.Title) == "string" then
    self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_System(self.SelectGiftParam.Title)
  else
    self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_System(_SP.MultiLanguageManager:GetLanguageTransData(self.SelectGiftParam.Title))
  end
  if "string" == type(self.SelectGiftParam.SecondTitle) then
    self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_Title(self.SelectGiftParam.SecondTitle)
    self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetTitleVisable(true)
  else
    self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetTitleVisable(false)
  end
  if "string" == type(self.SelectGiftParam.TitleIcon) then
    self.IconLoader:LoadIcon(self.SelectGiftParam.TitleIcon, self, self.OnLoadTitleIcon)
  else
    self.IconLoader:LoadIcon("/Game/UI/Common/Atlas/Icon/Title/icon_title_bag.icon_title_bag", self, self.OnLoadTitleIcon)
  end
end

function c_UMG_SelectGift_Popup_Main:UpdateSelectGiftUIInfo()
  local bConfirmDisable = not self.SelectGiftParam.ConfirmEnable
  self.WidgetBinding.Btn_Receive_bDisableNotHit = bConfirmDisable
  if self.SelectGiftParam.Type == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    self.WidgetBinding.SW_List_ActiveWidgetIndex = 0
    self.WidgetBP.UniFallView_Character:BP_ResetItems(#self.SelectGiftRealIDList)
  elseif self.SelectGiftParam.Type == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    self.WidgetBinding.SW_List_ActiveWidgetIndex = 1
    self.WidgetBP.UniFallView_Weapon:BP_ResetItems(#self.SelectGiftRealIDList)
  end
  if self.SelectGiftParam.ExternalSelection == true and type(self.SelectGiftParam.TipText) == "string" then
    self:SetWidgetLuaBindingValue("Text_Tips_Text", self.SelectGiftParam.TipText)
  else
    self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", self.SelectGiftParam.TipText)
  end
  if "string" == type(self.SelectGiftParam.ConfirmBtnText) then
    self:SetWidgetLuaBindingValue("Btn_Receive_Text_Info_Text", self.SelectGiftParam.ConfirmBtnText)
  end
end

function c_UMG_SelectGift_Popup_Main:PreviewCharacterList(SelectCharacterID)
  _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {
    CharacterID = SelectCharacterID,
    CharacterIDList = self.SelectGiftRealIDList
  }, "Preview")
end

function c_UMG_SelectGift_Popup_Main:PreviewMotiveList(SelectMotiveID)
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterMotivePreviewUI", {
    PreviewItemID = SelectMotiveID,
    PreviewItemList = self.SelectGiftRealIDList
  }, "CharacterMotivePreviewUI")
end

function c_UMG_SelectGift_Popup_Main:GetSelectGiftIDByEntryIndex(EntryIndex)
  return self.SelectGiftRealIDList[EntryIndex + 1]
end

function c_UMG_SelectGift_Popup_Main:UpdateSelectGiftWidgetSelectState(SelectGiftIndex)
  if self.SelectGiftIndex == SelectGiftIndex then
    return
  end
  local OldSelectEntryWidgetController = self.ViewModel:GetWidgetLuaObjectByID(self.EntryControllerIDMap[self.SelectGiftIndex])
  if OldSelectEntryWidgetController then
    OldSelectEntryWidgetController:UpdateSelectState(SelectGiftIndex)
  end
  local NewSelectEntryWidgetController = self.ViewModel:GetWidgetLuaObjectByID(self.EntryControllerIDMap[SelectGiftIndex])
  if NewSelectEntryWidgetController then
    NewSelectEntryWidgetController:UpdateSelectState(SelectGiftIndex)
  end
  self.SelectGiftIndex = SelectGiftIndex
end

function c_UMG_SelectGift_Popup_Main:FinishSelectGift()
  self.SelectGiftSystem:TryExitSystem()
end

function c_UMG_SelectGift_Popup_Main:BindEvent_Btn_Receive_ButtonClickedEvent()
  if UE.USPUIFunctionLibrary.IsAnimatinPlaying(self.WidgetBP, "Common_In") then
    return
  end
  if not self.SelectGiftParam.ConfirmEnable then
    return
  end
  if self.SelectGiftIndex == nil or self.SelectGiftIndex < 0 then
    return
  end
  local SelectGiftUseID = self.SelectGiftParam.ItemList[self.SelectGiftIndex + 1].ClaimItemID
  local SelectGiftRealID = self.SelectGiftRealIDList[self.SelectGiftIndex + 1]
  local args = {}
  args.content = ""
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010700208)
  args.isNotShowClose = true
  if self.SelectGiftParam.Type == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    local CharacterName = self.PlayerDetailDataModule:GetCharacterNameFromTable(SelectGiftRealID)
    local PopupTipID
    if self.SelectGiftParam.IsGachaSelfSeletct then
      local CharacterUnlock = self.PlayerDetailDataModule:IsCharacterUnlockByCharacterID(SelectGiftRealID)
      if CharacterUnlock then
        local CharacterConstellationLevel = self.PlayerDetailDataModule:GetCharacterConstellationLevelByCharacterID(SelectGiftRealID) or 0
        if CharacterConstellationLevel >= self.PlayerDetailDataModule:GetMaxConstellationLevel() then
          PopupTipID = 1971000035
        else
          PopupTipID = 1971000034
        end
      else
        PopupTipID = 1971000034
      end
    else
      PopupTipID = 1010700190
    end
    args.content = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(PopupTipID), CharacterName)
  elseif self.SelectGiftParam.Type == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    local MotiveNameTranKey = self.PlayerDetailDataModule:GetMotiveNameByTableID(SelectGiftRealID)
    args.content = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010700191), _SP.MultiLanguageManager:GetLanguageTransData(MotiveNameTranKey))
  end
  args.luaObject = self
  args.dates = {ClaimItemID = SelectGiftUseID}
  args.confirmCallBack = self.OnConfirmSelectGift
  args.cancelCallBack = self.OnCancelSelectGift
  local PopupSubModule = self:GetOtherSubModule("Popup")
  if not PopupSubModule then
    return
  end
  local PopupSystem = PopupSubModule:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    return
  end
  PopupSystem:OnOpenDialog(args)
end

function c_UMG_SelectGift_Popup_Main:OnConfirmSelectGift(Context)
  if type(Context) ~= "table" or not Context.ClaimItemID then
    return
  end
  local SelectGiftParam = self.SelectGiftParam
  if not SelectGiftParam.ConfirmEnable then
    return
  end
  if SelectGiftParam.ExternalSelection == true then
    if type(SelectGiftParam.ConfirmCallback) ~= "function" or "table" ~= type(SelectGiftParam.ConfirmCallbackTarget) then
      return
    end
    SelectGiftParam.ConfirmCallback(SelectGiftParam.ConfirmCallbackTarget, Context.ClaimItemID, SelectGiftParam.ConfirmCallbackContext)
  elseif SelectGiftParam.ConfirmCallBack then
    SelectGiftParam.ConfirmCallBack(Context.ClaimItemID)
  end
end

function c_UMG_SelectGift_Popup_Main:OnCancelSelectGift()
end

function c_UMG_SelectGift_Popup_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.SelectGiftSystem:TryExitSystem()
end

return c_UMG_SelectGift_Popup_Main

local C_SubModule_AffinityU_Travel_Together_Tips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function C_SubModule_AffinityU_Travel_Together_Tips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RomanticDateModule = self.ParentSubModule:GetOtherSubModule("RomanticDate")
  if not self.RomanticDateModule then
    _SP.Logger.LogError("C_SubModule_AffinityU_Travel_Together_Tips:OnInitialize RomanticDateModule is nil")
  else
    self.RomanticStateChangedBindID = self.RomanticDateModule:RegisterRomanticDateFlowStateChanged(self, self.OnRomanticStateChanged)
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("C_SubModule_AffinityU_Travel_Together_Tips:OnInitialize PlayerDetailDataModule is nil")
  end
end

function C_SubModule_AffinityU_Travel_Together_Tips:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.RomanticStateChangedBindID and self.RomanticDateModule then
    self.RomanticDateModule:UnRegisterRomanticDateFlowStateChanged(self.RomanticStateChangedBindID)
    self.RomanticStateChangedBindID = nil
  end
  self.RomanticDateModule = nil
end

function C_SubModule_AffinityU_Travel_Together_Tips:OnShow()
  if not self.RomanticDateModule then
    _SP.Logger.LogError("C_SubModule_AffinityU_Travel_Together_Tips:OnShow RomanticDateModule is nil")
    return
  end
  self.CharacterID = self.RomanticDateModule:GetCharacterID()
  if not self.CharacterID or self.CharacterID <= 0 then
    _SP.Logger.LogError("C_SubModule_AffinityU_Travel_Together_Tips:OnShow CharacterID is Invalid self.CharacterID %s ", tostring(self.CharacterID))
    return
  end
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("C_SubModule_AffinityU_Travel_Together_Tips:OnShow PlayerDetailDataModule is nil")
    return
  end
  self._CharacterName = self.PlayerDetailDataModule:GetCharacterName(self.CharacterID) or "ErrorCharacterID"
  self:SetWidgetLuaBindingLocalizedText("Text_Info_Text", 1951000139, nil, self._CharacterName)
  local InstID = self.PlayerDetailDataModule:GetInstIDByCharacterID(self.CharacterID) or 0
  self.WidgetBP.Img_Avatar:SetVisibility(UE.ESlateVisibility.Collapsed)
  local card_icon_path = self.PlayerDetailDataModule:GetCharacterCardIcon(InstID) or nil
  if card_icon_path then
    self.IconLoader:LoadIcon(card_icon_path, self, self.SetTextureAsset, self.WidgetBP.Img_Avatar)
  else
    _SP.Logger.LogCfgError("C_CharacterClientTable", self.CharacterID, "CardIcon", "C_SubModule_AffinityU_Travel_Together_Tips:OnShow CardIcon path is nil")
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function C_SubModule_AffinityU_Travel_Together_Tips:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function C_SubModule_AffinityU_Travel_Together_Tips:OnInputDeviceChanged(DeviceType)
  if 1 == DeviceType then
    self.WidgetBinding.InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.InputPrompt_Txt_Key_Text = "<img id=\"O\"/>"
  elseif 2 == DeviceType then
    self.WidgetBinding.InputPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:SetWidgetLuaBindingLocalizedText("InputPrompt_Txt_Key_Text", 1000001002)
  elseif 3 == DeviceType then
    self.WidgetBinding.InputPrompt_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function C_SubModule_AffinityU_Travel_Together_Tips:SetTextureAsset(Texture, WidgetBp)
  if not Texture then
    return
  end
  WidgetBp:SetBrushFromTexture(Texture, true)
  WidgetBp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function C_SubModule_AffinityU_Travel_Together_Tips:OnRomanticStateChanged(State)
  if not self.RomanticDateModule then
    _SP.Logger.LogError("C_SubModule_AffinityU_Travel_Together_Tips:OnRomanticStateChanged RomanticDateModule is nil")
    return
  end
  if not State or not _SP.SPUtil.TableContains(self.RomanticDateModule.SubModuleConfig.RomanticDateFlowState, State) then
    _SP.Logger.LogError("C_SubModule_AffinityU_Travel_Together_Tips:OnRomanticStateChanged State Invalid State %s", tostring(State))
    return
  end
  if State == self.RomanticDateModule.SubModuleConfig.RomanticDateFlowState.ReqExit then
    self.ViewModel:CloseWidget(self.WidgetName)
    self.ParentSubModule:ExitTravelTogetherUI()
  end
end

function C_SubModule_AffinityU_Travel_Together_Tips:BindEvent_Btn_Exit_Btn_ClickArea_OnClicked()
  if self:GetOtherSubModule("Popup") then
    local popup = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
    local args = {}
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1951000027)
    args.content = _SP.MultiLanguageManager:GetLanguageTransData(1951000140)
    args.confirmCallBack = self.RealExit
    args.cancelCallBack = self.Cancel
    args.luaObject = self
    if popup then
      popup:OnOpenDialog(args)
    else
      _SP.Logger.LogError("C_SubModule_AffinityU_Travel_Together_Tips:BindEvent_Btn_Exit_Btn_ClickArea_OnClicked PopupSystem is nil!")
    end
  else
    _SP.Logger.LogError("C_SubModule_AffinityU_Travel_Together_Tips:BindEvent_Btn_Exit_Btn_ClickArea_OnClicked popup_module is nil!")
  end
end

function C_SubModule_AffinityU_Travel_Together_Tips:Cancel()
end

function C_SubModule_AffinityU_Travel_Together_Tips:RealExit()
  if not self.RomanticDateModule then
    _SP.Logger.LogError("C_SubModule_AffinityU_Travel_Together_Tips:RealExit RomanticDateModule is nil")
    return
  end
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ParentSubModule:ExitTravelTogetherUI()
  self.RomanticDateModule:ExitRomanticDate(2)
end

function C_SubModule_AffinityU_Travel_Together_Tips:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.PhysicalKeyName == "O" or UIInputEvent.PhysicalKeyName == "Gamepad_FaceButton_Right" then
      self:BindEvent_Btn_Exit_Btn_ClickArea_OnClicked()
      return true
    elseif UIInputEvent.PhysicalKeyName == "E" or UIInputEvent.PhysicalKeyName == "Gamepad_LeftThumbstick" then
      if not self.RomanticDateModule then
        _SP.Logger.LogError("C_SubModule_AffinityU_Travel_Together_Tips:OnKeyHappened_UIManager RomanticDateModule is nil")
        return false
      end
      local curInteractionType = self.RomanticDateModule:GetRomanticDateInteractionType()
      if curInteractionType == _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType.HoldHand or curInteractionType == _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType.Follow then
        self.RomanticDateModule:StopRomanticDateAction()
        return true
      end
    end
  end
  return false
end

return C_SubModule_AffinityU_Travel_Together_Tips

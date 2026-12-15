local c_UMG_RegionalReward_Accepted = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RegionalReward_Accepted:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Annotation_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Map_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Map_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Map_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Overlay_Map_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if BottomPopupModule then
    self.BottomPopupSystem = BottomPopupModule:GetSubModuleSystem("BottomPopup")
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.Info = {}
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Text_InputPrompt_Text", 1831100026)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Map_Text_InputPrompt_Text", 1831100030)
  self:SetWidgetLuaBindingValue("InputPrompt_Map_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Btn_Map_Visibility", UE.ESlateVisibility.Collapsed)
  self.LoadIconNum = 0
end

function c_UMG_RegionalReward_Accepted:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self.WidgetBP.InputPrompt.UMG_InputPrompt:WBPSetText("<img id=\"Gamepad_Special_Right\"/>")
    self.WidgetBP.InputPrompt_Map.UMG_InputPrompt:WBPSetText("<img id=\"Gamepad_Special_Left\"/>")
  else
    self.WidgetBP.InputPrompt.UMG_InputPrompt:WBPSetText("<img id=\"H\"/>")
    self.WidgetBP.InputPrompt_Map.UMG_InputPrompt:WBPSetText("<img id=\"M\"/>")
  end
end

function c_UMG_RegionalReward_Accepted:OnUnInitialize()
  self.Info = nil
  self.BottomPopupSystem = nil
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_RegionalReward_Accepted:OnShow()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SetWidgetLuaBindingLocalizedText("Text_Annotation_Text", 1831100001)
  self.WidgetBP.InputPrompt.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.InputPrompt_Map.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RegionalReward_Accepted:OnInterfaceDetail()
  self:BindEvent_Btn_Click_OnClicked()
end

function c_UMG_RegionalReward_Accepted:BindEvent_Btn_Click_OnClicked()
  self:CloseCurWidget()
  local MonsterHuntModule = self:GetOtherSubModule("MonsterHunt")
  if not MonsterHuntModule then
    _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup: MonsterHuntModule is nil")
    return
  end
  local HuntSource = MonsterHuntModule.OpenDetectiveHandbookSource
  MonsterHuntModule:OpenDetectiveHandbook(HuntSource.AcceptNotice)
end

function c_UMG_RegionalReward_Accepted:BindEvent_Btn_Map_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RegionalReward_Accepted:BindEvent_Btn_Map_OnClicked")
  _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "BigMapPanel", {}, false)
end

function c_UMG_RegionalReward_Accepted:OnHidden()
end

function c_UMG_RegionalReward_Accepted:OnLoadData(TipsInfo)
  self.Info = TipsInfo
  local CHuntData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, self.Info.Data.HuntID)
  local PHuntData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntTable, self.Info.Data.HuntID)
  if not CHuntData or not PHuntData then
    _SP.Logger.LogCfgError("P_HuntTable,C_HuntUITable", self.Info.Data.HuntID, nil, "c_UMG_RegionalReward_Accepted:OnLoadData CHuntData or PHuntData is nil")
    self:CloseCurWidget()
    return
  end
  local TextNameID = CHuntData.NameID or 0
  self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", TextNameID)
  local BossWidget = self.WidgetBP.Boss
  BossWidget.SW_State:SetActiveWidgetIndex(0)
  BossWidget.WidgetSwitcher_Refreshable:SetActiveWidgetIndex(0)
  BossWidget.CanvasPanel_BillboardLight:SetVisibility(UE.ESlateVisibility.Collapsed)
  BossWidget.WidgetSwitcher_Wanted:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  BossWidget.Img_Decoration:SetVisibility(UE.ESlateVisibility.Collapsed)
  BossWidget.Btn_Click:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.LoadIconNum = 3
  self.bLoadFinished = false
  local IconPath = CHuntData.HuntIconPath or ""
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, BossWidget, "Icon_CharArtBg")
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, BossWidget, "Icon_CharArt_NotAccepted")
  local Quality = PHuntData.Difficulty or 1
  local QualityIconPath = BossWidget.QualityIconPathMap[Quality] or ""
  self.IconLoader:LoadIcon(QualityIconPath, self, self.OnLoadIcon, BossWidget, "Img_Level")
  BossWidget.WidgetSwitcher_Wanted:SetActiveWidgetIndex(3 - Quality)
  local TargetName = _SP.MultiLanguageManager:GetLanguageTransData(TextNameID)
  BossWidget.Text_Name_NotAccepted:SetText(TargetName)
  if CHuntData.DecorationIsShow and (1 == CHuntData.DecorationIsShow or CHuntData.DecorationIsShow == true) then
    BossWidget.Overlay_LevelBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    BossWidget.Overlay_LevelBg:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RegionalReward_Accepted:OnLoadIcon(TargetTexture, Widget, WidgetName)
  self.LoadIconNum = math.max((self.LoadIconNum or 1) - 1, 0)
  if TargetTexture and Widget and WidgetName and Widget[WidgetName] then
    Widget[WidgetName]:SetBrushFromTexture(TargetTexture)
  else
    _SP.Logger.LogWarn("c_UMG_RegionalReward_Accepted:OnLoadIcon load failed")
  end
  if self.BottomPopupSystem and 0 == self.LoadIconNum and not self.bLoadFinished then
    self.bLoadFinished = true
    self.BottomPopupSystem:OnLoadDataFinished()
  end
end

function c_UMG_RegionalReward_Accepted:CloseCurWidget()
  if self.BottomPopupSystem then
    self.BottomPopupSystem:TryCloseWidget(self.ControllerID)
  end
end

function c_UMG_RegionalReward_Accepted:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_M then
      self:BindEvent_Btn_Map_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_H then
      self:BindEvent_Btn_Click_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
      self:BindEvent_Btn_Map_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Menu then
      self:BindEvent_Btn_Click_OnClicked()
      return true
    end
  end
  return false
end

return c_UMG_RegionalReward_Accepted

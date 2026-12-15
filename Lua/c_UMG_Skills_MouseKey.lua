local c_UMG_Skills_MouseKey = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Skills_MouseKey:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_01_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_01_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_02_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Hold_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Spacer_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Hold_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:_ControlSecondSkillIconShow(false)
  self:_InitializeSpacerVisible()
  self.NoticeSkillIconSys = self.ParentSubModule:GetSubModuleSystem("NoticeSkillIcon")
  if not self.NoticeSkillIconSys then
    _SP.Logger.LogWarn("c_UMG_Skills_MouseKey:OnInitialize() : NoticeSkillIconSys is nil")
    return
  end
end

function c_UMG_Skills_MouseKey:OnUnInitialize()
  self:_UnInitializeSpacerVisible()
end

function c_UMG_Skills_MouseKey:OnShow()
  self:SetWidgetLuaBindingValue("Text_Hold_Text", "HOLD")
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:RefreshSpacerVisible()
end

function c_UMG_Skills_MouseKey:OnHidden()
  _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
end

function c_UMG_Skills_MouseKey:OnInputDeviceChanged(DeviceType)
  if self.NoticeSkillIconSys then
    self.NoticeSkillIconSys:OnInputDeviceChanged(DeviceType)
  end
end

function c_UMG_Skills_MouseKey:SetSkillIconStr(IconStr, bHold)
  if nil ~= IconStr then
    self:SetWidgetLuaBindingValue("UMG_InputPrompt_01_Txt_Key_Text", IconStr)
    self:SetWidgetLuaBindingValue("CanvasPanel_Hold_Visibility", bHold and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  else
    _SP.Logger.LogError("c_UMG_Skills_MouseKey:SetSkillIconStr IconStr is nil Please Check")
  end
end

function c_UMG_Skills_MouseKey:SetSkillIconActive(bActive)
  self:SetWidgetLuaBindingValue("UMG_InputPrompt_01_Txt_Key_RenderOpacity", bActive and 1 or 0.35)
end

function c_UMG_Skills_MouseKey:_ControlSecondSkillIconShow(bShow, IconStr)
  if bShow and IconStr then
    self:SetWidgetLuaBindingValue("UMG_InputPrompt_02_WBPText", IconStr)
    self:SetWidgetLuaBindingValue("Image_Add_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_InputPrompt_02_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Image_Add_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_InputPrompt_02_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Skills_MouseKey:_InitializeSpacerVisible()
  self.bSpacerVisible = nil
  self.SpacerVisibleByCharacterID = {}
  local ConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillUIConfigTable)
  if ConfigTable then
    for _, Row in pairs(ConfigTable) do
      self.SpacerVisibleByCharacterID[Row.CharacterID] = Row.bShowSpacer
    end
  else
    _SP.Logger.LogCfgError("C_SkillUIConfigTable", nil, nil, "c_UMG_Skills_MouseKey:_InitializeSpacerVisible: C_SkillUIConfigTable not found")
  end
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  end
  if self.CharacterOperatorSystem then
    self.OnRoleChangedHandle = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleChanged)
  else
    _SP.Logger.LogWarn("c_UMG_Skills_MouseKey:_InitializeSpacerVisible: CharacterOperatorSystem is nil")
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
end

function c_UMG_Skills_MouseKey:_UnInitializeSpacerVisible()
  if self.CharacterOperatorSystem and self.OnRoleChangedHandle then
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.OnRoleChangedHandle)
    self.OnRoleChangedHandle = nil
  end
end

function c_UMG_Skills_MouseKey:OnRoleChanged()
  self:RefreshSpacerVisible()
end

function c_UMG_Skills_MouseKey:RefreshSpacerVisible()
  self:SetSpacerVisible(self:GetShowSpacerByRoleID())
end

function c_UMG_Skills_MouseKey:GetShowSpacerByRoleID()
  if not self.CharacterOperatorSystem then
    return false
  end
  local CurRoleID = self.CharacterOperatorSystem:GetCurRoleID()
  if not CurRoleID or CurRoleID <= 0 then
    return false
  end
  local CharacterID = CurRoleID
  if self.PlayerDetailDataModule then
    local TableCharacterID = self.PlayerDetailDataModule:GetCharacterIDByInstID(CurRoleID)
    if TableCharacterID and TableCharacterID > 0 then
      CharacterID = TableCharacterID
    end
  end
  return self.SpacerVisibleByCharacterID[CharacterID] == true
end

function c_UMG_Skills_MouseKey:SetSpacerVisible(bShow)
  if self.bSpacerVisible == bShow then
    return
  end
  self.bSpacerVisible = bShow
  self:SetWidgetLuaBindingValue("Spacer_Left_Visibility", bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

return c_UMG_Skills_MouseKey

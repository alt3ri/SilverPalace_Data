local c_UMG_Activity_Common_RoleInformation = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_Common_RoleInformation:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_ElementIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Txt_NameTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_IdentityTable, nil, nil)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, nil, nil)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.DisplayCharacterID = 0
end

function c_UMG_Activity_Common_RoleInformation:OnUnInitialize()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Activity_Common_RoleInformation:OnShow()
end

function c_UMG_Activity_Common_RoleInformation:OnHidden()
end

function c_UMG_Activity_Common_RoleInformation:SetContent(RoleInfo)
  if nil == RoleInfo then
    return
  end
  local C_IdentityTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, RoleInfo.Identity_Type)
  if not C_IdentityTable then
    _SP.Logger.LogCfgError("C_IdentityTable", RoleInfo.Identity_Type, nil, "c_UMG_Activity_Common_RoleInformation cant find Identity config Identity_Type:%d in C_CharacterClientTable", RoleInfo.Identity_Type)
  else
    local IdentityPath = C_IdentityTable.WhiteIconPath
    if IdentityPath and "" ~= IdentityPath then
      self.IconLoader:LoadIcon(IdentityPath, self, self.OnLoadIcon, "Identity")
    end
    self:SetWidgetLuaBindingLocalizedText("Txt_Identity_Text", C_IdentityTable.Name)
  end
  local C_CharacterElementTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, RoleInfo.Element_Type)
  if not C_CharacterElementTable then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_RoleInformation cant find Element config Element_Type:%d in C_CharacterElementTable", RoleInfo.Element_Type)
  else
    local ElementPath = C_CharacterElementTable.ElementIconGradientColor
    if ElementPath and "" ~= ElementPath then
      self.IconLoader:LoadIcon(ElementPath, self, self.OnLoadIcon, "Element")
    end
  end
  self:SetWidgetLuaBindingLocalizedText("Txt_NameTitle_Text", RoleInfo.Name)
  self.DisplayCharacterID = RoleInfo.DisplayCharacterID
end

function c_UMG_Activity_Common_RoleInformation:OnLoadIcon(Texture, Type)
  if not Texture then
    return
  end
  if "Identity" == Type then
    self.WidgetBinding.Img_Icon_SetBrushFromTexture = Texture
  elseif "Element" == Type then
    self.WidgetBinding.Img_ElementIcon_SetBrushFromTexture = Texture
  end
end

function c_UMG_Activity_Common_RoleInformation:BindEvent_Circle_OnClicked()
  if not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
      if PopupSystem then
        PopupSystem:ShowToastWidgetByID(1010900093)
      end
    end
    return
  end
  if 0 == self.DisplayCharacterID then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_RoleInformation cant find DisplayCharacterID :%d", self.DisplayCharacterID)
    return
  end
  self:GetOtherSubModule("CommonActivityUI"):GetSubModuleSystem("ActivityInfo"):PreviewCharacter({
    CharacterID = self.DisplayCharacterID
  })
end

return c_UMG_Activity_Common_RoleInformation

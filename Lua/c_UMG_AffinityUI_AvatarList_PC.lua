local c_UMG_AffinityUI_AvatarList_PC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_AvatarList_PC:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self.RedDotUIModule = self.ParentSubModule:GetOtherSubModule("RedDotUI")
  self._CharacterListRedDotRegisterID = nil
  self:_RegisterCharacterListRedDot()
  self:CreateAvatarListHandle()
end

function c_UMG_AffinityUI_AvatarList_PC:OnUnInitialize()
  self:_UnRegisterCharacterListRedDot()
  self:ClearAvatarListHandle()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_AffinityUI_AvatarList_PC:OnShow()
  local CharacterListLen = _SP.SPUtil.CountTableNum(self.AffinityMainUI:GetCharacterDataList())
  if self.AvatarListHandle then
    self.AvatarListHandle:RefreshAvatarList(CharacterListLen)
  end
end

function c_UMG_AffinityUI_AvatarList_PC:OnHidden()
end

function c_UMG_AffinityUI_AvatarList_PC:CreateAvatarListHandle()
  self:ClearAvatarListHandle()
  self.AvatarListHandle = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.AvatarListControllerPath).New(self.ViewModel, self, self.WidgetBP.UniFallView_HeadList)
  self.AvatarListHandle:SetParentType(self.ParentSubModule.SubModuleConfig.AvatarListParentType.PC)
end

function c_UMG_AffinityUI_AvatarList_PC:ClearAvatarListHandle()
  if self.AvatarListHandle then
    self.AvatarListHandle:OnDestruct()
    self.AvatarListHandle = nil
  end
end

function c_UMG_AffinityUI_AvatarList_PC:BindEvent_Button_SelectCharacter_OnClicked()
  self.AffinityMainUI:BroadcastOpenCharacterList()
end

function c_UMG_AffinityUI_AvatarList_PC:_RegisterCharacterListRedDot()
  if self._CharacterListRedDotRegisterID then
    return
  end
  if not self.RedDotUIModule then
    _SP.Logger.LogWarn("[AffinityUI] c_UMG_AffinityUI_AvatarList_PC:_RegisterCharacterListRedDot RedDotUIModule is nil")
    return
  end
  local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_CharacterList
  if not RedDotType then
    _SP.Logger.LogWarn("[AffinityUI] c_UMG_AffinityUI_AvatarList_PC:_RegisterCharacterListRedDot Affinity_CharacterList is nil")
    return
  end
  local RedDotWidget = self.WidgetBP and self.WidgetBP.UMG_Common_RedDot
  if not RedDotWidget then
    _SP.Logger.LogWarn("[AffinityUI] c_UMG_AffinityUI_AvatarList_PC:_RegisterCharacterListRedDot UMG_Common_RedDot is nil")
    return
  end
  self._CharacterListRedDotRegisterID = self.RedDotUIModule:RegisterRedDotWidget(RedDotType, RedDotWidget, nil)
end

function c_UMG_AffinityUI_AvatarList_PC:_UnRegisterCharacterListRedDot()
  if not self._CharacterListRedDotRegisterID then
    return
  end
  if not self.RedDotUIModule then
    _SP.Logger.LogWarn("[AffinityUI] c_UMG_AffinityUI_AvatarList_PC:_UnRegisterCharacterListRedDot RedDotUIModule is nil")
    self._CharacterListRedDotRegisterID = nil
    return
  end
  self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self._CharacterListRedDotRegisterID)
  self._CharacterListRedDotRegisterID = nil
end

return c_UMG_AffinityUI_AvatarList_PC

local c_UMG_AffinityUIList_Mobile = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUIList_Mobile:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self:CreateAvatarListHandle()
end

function c_UMG_AffinityUIList_Mobile:OnUnInitialize()
  self:ClearAvatarListHandle()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_AffinityUIList_Mobile:OnShow()
  local CharacterListLen = _SP.SPUtil.CountTableNum(self.AffinityMainUI:GetCharacterDataList())
  if self.AvatarListHandle then
    self.AvatarListHandle:RefreshAvatarList(CharacterListLen)
  end
end

function c_UMG_AffinityUIList_Mobile:OnHidden()
end

function c_UMG_AffinityUIList_Mobile:CreateAvatarListHandle()
  self:ClearAvatarListHandle()
  self.AvatarListHandle = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.AvatarListControllerPath).New(self.ViewModel, self, self.WidgetBP.UniFallView_HeadList)
  self.AvatarListHandle:SetParentType(self.ParentSubModule.SubModuleConfig.AvatarListParentType.Mobile)
end

function c_UMG_AffinityUIList_Mobile:ClearAvatarListHandle()
  if self.AvatarListHandle then
    self.AvatarListHandle:OnDestruct()
    self.AvatarListHandle = nil
  end
end

function c_UMG_AffinityUIList_Mobile:BindEvent_Button_SelectCharacter_OnClicked()
  self.AffinityMainUI:BroadcastOpenCharacterList()
end

return c_UMG_AffinityUIList_Mobile

local SM_Common_CharacterGuideBook = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_CharacterGuideBook.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterGuideBook/SMC_Common_CharacterGuideBook"):New()
SM_Common_CharacterGuideBook.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterGuideBook/SL_Common_CharacterGuideBook"):New()

function SM_Common_CharacterGuideBook:OnConstruct(MainModuleConfig)
  self._data_system = self:GetSubModuleSystem("Data")
end

function SM_Common_CharacterGuideBook:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterGuideBook,
    WidgetName = "UMG_CharacterGuideBook"
  })
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
end

function SM_Common_CharacterGuideBook:OnUnInitialize()
end

function SM_Common_CharacterGuideBook:OnSystemFunctionActive(Params, SystemFunctionType)
  local character_id
  if nil ~= Params and nil ~= Params.SwitcherParams then
    character_id = Params.SwitcherParams.CharacterID
  elseif nil ~= Params and nil ~= Params.ActiveParams and Params.ActiveParams.CharacterGuideBook and type(Params.ActiveParams.CharacterGuideBook.CharacterID) == "number" then
    character_id = Params.ActiveParams.CharacterGuideBook.CharacterID
  end
  if nil ~= character_id then
    self._data_system:SetCurrentCharacterID(character_id)
  elseif nil ~= self.PlayerDetailDataModule then
    self._data_system:SetCurrentCharacterID(self.PlayerDetailDataModule:GetGuideBookGuidingCharacterID())
  end
  local tab_index
  if nil ~= Params and nil ~= Params.SwitcherParams then
    tab_index = Params.SwitcherParams.TabIndex
  elseif nil ~= Params and nil ~= Params.ActiveParams and Params.ActiveParams.CharacterGuideBook and "number" == type(Params.ActiveParams.CharacterGuideBook.TabIndex) then
    tab_index = Params.ActiveParams.CharacterGuideBook.TabIndex
  end
  if nil ~= tab_index then
    self._data_system:SetTabIndex(tab_index)
  else
    self._data_system:SetTabIndex(1)
  end
  self:OpenWidget("UMG_CharacterGuideBook")
end

function SM_Common_CharacterGuideBook:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.HandleProxy ~= nil and self.HandleProxy:IsSwitcherParamsValuable() then
    self.HandleProxy:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterGuideBook, {
      CharacterID = self._data_system:GetCurrentCharacterID(),
      TabIndex = self._data_system:GetTabIndex()
    })
  end
  self:CloseWidget("UMG_CharacterGuideBook")
end

function SM_Common_CharacterGuideBook:TryExitSystem()
  if self.HandleProxy == nil then
    return
  end
  self.HandleProxy:TryExitSystem()
end

function SM_Common_CharacterGuideBook:GetCurrentCharacterID()
  return self._data_system:GetCurrentCharacterID()
end

function SM_Common_CharacterGuideBook:SetCurrentCharacterID(character_id)
  return self._data_system:SetCurrentCharacterID(character_id)
end

function SM_Common_CharacterGuideBook:GetTabIndex()
  return self._data_system:GetTabIndex()
end

function SM_Common_CharacterGuideBook:SetTabIndex(index)
  return self._data_system:SetTabIndex(index)
end

function SM_Common_CharacterGuideBook:IsTabAvailable(index)
  return self._data_system:IsTabAvailable(index)
end

function SM_Common_CharacterGuideBook:GetOwnedCharacterDataList()
  return self._data_system:GetOwnedCharacterDataList()
end

function SM_Common_CharacterGuideBook:GetUnownedCharacterDataList()
  local LimitCharaterID = self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetCurrentFamilyCharacterID()
  local CharacterList = self._data_system:GetUnownedCharacterDataList() or {}
  local NewCharacterList = {}
  for _, characterData in pairs(CharacterList) do
    if characterData.character_id ~= LimitCharaterID then
      NewCharacterList[#NewCharacterList + 1] = characterData
    end
  end
  return NewCharacterList
end

return SM_Common_CharacterGuideBook

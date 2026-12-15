local SM_Common_CharacterAcquisition = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CharacterAcquisition.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterAcquisition/SMC_Common_CharacterAcquisition"):New()
SM_Common_CharacterAcquisition.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterAcquisition/SL_Common_CharacterAcquisition"):New()

function SM_Common_CharacterAcquisition:OnConstruct(MainModuleConfig)
end

function SM_Common_CharacterAcquisition:OnInitialize(MainModuleConfig)
  self.SystemFunctionCharacterAcquisitionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterAcquisitionUI)
  if self.SystemFunctionCharacterAcquisitionHandle then
    self.SystemFunctionCharacterAcquisitionHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.SystemFunctionCharacterAcquisitionHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function SM_Common_CharacterAcquisition:OnUnInitialize()
  if self.SystemFunctionCharacterAcquisitionHandle then
    self.SystemFunctionCharacterAcquisitionHandle:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionCharacterAcquisitionHandle:UnRegisterOnSystemFunctionDeActive()
    self.SystemFunctionCharacterAcquisitionHandle = nil
  end
end

function SM_Common_CharacterAcquisition:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  local CharacterAcquisitionSys = self:GetSubModuleSystem("CharacterAcquisitionSys")
  if CharacterAcquisitionSys then
    CharacterAcquisitionSys:SetCharacterData(Params.ActiveParams.PreciousAwardShow)
  end
  self:OpenWidget("UMG_CharacterAcquisition_Popup")
end

function SM_Common_CharacterAcquisition:OnSystemFunctionDeActive(Params)
  self:CloseWidget("UMG_CharacterAcquisition_Popup")
end

function SM_Common_CharacterAcquisition:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return SM_Common_CharacterAcquisition

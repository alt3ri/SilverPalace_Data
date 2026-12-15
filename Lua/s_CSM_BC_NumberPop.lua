local s_CSM_BC_NumberPop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BC_NumberPop:OnConstruct()
  _SP.Logger.Log(string.format("s_CSM_BC_NumberPop:OnConstruct:"))
end

function s_CSM_BC_NumberPop:OnInitialize()
  _SP.Logger.Log(string.format("s_CSM_BC_NumberPop:OnInitialize:"))
  self.SettingChangeHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnSettingChanged)
  self:ProcessSettingChanged(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
end

function s_CSM_BC_NumberPop:OnUnInitialize()
  _SP.Logger.Log(string.format("s_CSM_BC_NumberPop:OnUnInitialize:"))
  if self.SettingChangeHandle ~= nil then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.SettingChangeHandle)
    self.SettingChangeHandle = nil
  end
end

function s_CSM_BC_NumberPop:GetNumberPopSystem()
  local NumberPopSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UNumberPopSystem.StaticClass())
  if nil == NumberPopSystem then
    _SP.Logger.LogError(string.format("s_CSM_BC_NumberPop:GetNumberPopSystem:: NumberPopSystem is nil."))
  end
  return NumberPopSystem
end

function s_CSM_BC_NumberPop:OnSettingChanged(ChangedSettingId)
  for k, v in pairs(ChangedSettingId) do
    if true == v then
      self:ProcessSettingChanged(k)
    end
  end
end

function s_CSM_BC_NumberPop:ProcessSettingChanged(InKey)
  if InKey == _SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage then
    local SettingValue = _SP.GameSettingSystem:GetSettingValue(InKey)
    local NumberPopSystem = self:GetNumberPopSystem()
    if nil ~= NumberPopSystem then
      local NumberPopLanguage = 1 == SettingValue and UE.ENumberPopLanguage.NPL_Chinese or UE.ENumberPopLanguage.NPL_English
      NumberPopSystem:SetTextLanguage(NumberPopLanguage)
    end
  end
end

return s_CSM_BC_NumberPop

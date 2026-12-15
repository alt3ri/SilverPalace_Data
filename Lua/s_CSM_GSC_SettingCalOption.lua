local s_CSM_GSC_SettingCalOption = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GSC_SettingCalOption:OnConstruct(waitingList)
  self._calOptionNum = 0
  self._settingOptions = {}
  self._settingChanges = {}
end

function s_CSM_GSC_SettingCalOption:OnInitialize(waitingList)
end

function s_CSM_GSC_SettingCalOption:OnClear(waitingList)
end

function s_CSM_GSC_SettingCalOption:OnUnInitialize()
  self._calOptionNum = 0
  self._settingOptions = {}
  self._settingChanges = {}
end

function s_CSM_GSC_SettingCalOption:CalOption(DefaultOption)
  self._calOptionNum = #_SP.GameSettingSystem._onGameSettingCalOptionDelegate.BindIndexInfo
  self._settingOptions = {}
  self._settingChanges = {}
  if 0 == self._calOptionNum then
    self.ParentSubModule.SubSystems.GameSettingCenter:SetCalOption(self._settingOptions, self._settingChanges)
  else
    _SP.GameSettingSystem:_tryBroadcastGameSettingCalOption(DefaultOption, self, self.CalOptionCollection)
  end
end

function s_CSM_GSC_SettingCalOption:_decrementAndCheck()
  self._calOptionNum = self._calOptionNum - 1
  if 0 == self._calOptionNum then
    self.ParentSubModule.SubSystems.GameSettingCenter:SetCalOption(self._settingOptions, self._settingChanges)
  end
end

function s_CSM_GSC_SettingCalOption:CalOptionCollection(Type, Options, Changes)
  if not Options then
    _SP.Logger.LogError("s_CSM_GSC_SettingCalOption:OnOptionCallBack Options is nil! Type = %d", Type)
    self:_decrementAndCheck()
    return
  end
  if type(Options) ~= "table" then
    _SP.Logger.LogError("s_CSM_GSC_SettingCalOption:OnOptionCallBack Options is not table! Type = %d", Type)
    self:_decrementAndCheck()
    return
  end
  if Changes and type(Changes) ~= "table" then
    _SP.Logger.LogError("s_CSM_GSC_SettingCalOption:OnOptionCallBack Changes is not table! Type = %d", Type)
    self:_decrementAndCheck()
    return
  end
  for SettingID, OptionInfo in pairs(Options) do
    self._settingOptions[SettingID] = OptionInfo
  end
  self._settingChanges[Type] = Changes
  self:_decrementAndCheck()
end

return s_CSM_GSC_SettingCalOption

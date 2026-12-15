local GameCustomSetting = {}

function GameCustomSetting:OnInitialize()
  _SP.Logger.Log("GameCustomSetting:OnInitialize")
  self._customSettingCacheOnly = {}
  self._customUserSetting = nil
  self._customCommonSetting = nil
  self._onGameCustomSettingChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._gameCustomSettingSaveDelegate = _SP.DeclarationUtil.LuaDelegate()
  self._bInitCustomUserSetting = false
  self._bInitCustomCommonSetting = false
end

function GameCustomSetting:OnUnInitialize()
  _SP.Logger.Log("GameCustomSetting:OnUnInitialize")
  if self._onGameCustomSettingChangedDelegate then
    self._onGameCustomSettingChangedDelegate:RemoveAll()
    self._onGameCustomSettingChangedDelegate = nil
  end
  if self._gameCustomSettingSaveDelegate then
    self._gameCustomSettingSaveDelegate:UnBind()
    self._gameCustomSettingSaveDelegate = nil
  end
  self._customUserSetting = nil
  self._customCommonSetting = nil
end

function GameCustomSetting:RegisterGameCustomSettingChangedDelegate(luaobject, callback, ...)
  return self._onGameCustomSettingChangedDelegate:Register(luaobject, callback, ...)
end

function GameCustomSetting:UnRegisterGameCustomSettingChangedDelegate(BindID)
  self._onGameCustomSettingChangedDelegate:UnRegister(BindID)
end

function GameCustomSetting:BindGameCustomSettingSaveDelegate(luaobject, callback, ...)
  if self._gameCustomSettingSaveDelegate:IsBinded() then
    _SP.Logger.LogWarn("GameCustomSetting:BindGameCustomSettingSaveDelegate already bound!")
    return
  end
  self._gameCustomSettingSaveDelegate:Bind(luaobject, callback, ...)
end

function GameCustomSetting:UnBindGameCustomSettingSaveDelegate()
  self._gameCustomSettingSaveDelegate:UnBind()
end

function GameCustomSetting:InitCustomCommonSetting(CustomSetting)
  _SP.Logger.Log("GameCustomSetting:InitCustomCommonSetting")
  if self._bInitCustomCommonSetting then
    _SP.Logger.LogWarn("GameCustomSetting:InitCustomCommonSetting already initialized")
    return
  end
  if self._customUserSetting == nil then
    self._customUserSetting = {}
  end
  self._customCommonSetting = CustomSetting
  local CustomIDs = {}
  for CustomSettingID, v in pairs(self._customCommonSetting) do
    table.insert(CustomIDs, CustomSettingID)
  end
  self._onGameCustomSettingChangedDelegate:Broadcast(CustomIDs)
  self._bInitCustomCommonSetting = true
end

function GameCustomSetting:InitCustomUserSetting(CustomSetting)
  _SP.Logger.Log("GameCustomSetting:InitCustomUserSetting")
  if self._bInitCustomUserSetting then
    _SP.Logger.LogWarn("GameCustomSetting:InitCustomUserSetting already initialized")
    return
  end
  if self._customUserSetting == nil then
    self._customUserSetting = {}
  end
  if CustomSetting then
    for CustomSettingID, SettingInfo in pairs(CustomSetting) do
      if self._customUserSetting[CustomSettingID] == nil then
        self._customUserSetting[CustomSettingID] = SettingInfo
      end
    end
  end
  local CustomIDs = {}
  for CustomSettingID, _ in pairs(self._customUserSetting) do
    table.insert(CustomIDs, CustomSettingID)
  end
  self._onGameCustomSettingChangedDelegate:Broadcast(CustomIDs)
  self._bInitCustomUserSetting = true
end

function GameCustomSetting:SetCustomSetting(Type, CustomSettingID, SettingInfo)
  if not (_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User ~= Type or self._customUserSetting) or _SP.DataManager.DataEnumTypeConfig.ECustomSettingType.Common == Type and not self._customCommonSetting then
    _SP.Logger.Log("GameCustomSetting:SetCustomSetting _customSetting is nil.")
    return
  end
  if _SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User == Type then
    self._customUserSetting[CustomSettingID] = SettingInfo
  elseif _SP.DataManager.DataEnumTypeConfig.ECustomSettingType.Common == Type then
    self._customCommonSetting[CustomSettingID] = SettingInfo
  else
    _SP.Logger.Log("GameCustomSetting:SetCustomSetting Type invalid. Type: %d", Type)
    return
  end
  self._onGameCustomSettingChangedDelegate:Broadcast({CustomSettingID})
end

function GameCustomSetting:SaveCustomCommonSetting()
  _SP.Logger.Log("GameCustomSetting:SaveCustomCommonSetting")
  if not self._bInitCustomUserSetting or not self._bInitCustomCommonSetting then
    _SP.Logger.Log("GameCustomSetting:SaveCustomCommonSetting Don't save now.")
    return
  end
  self._gameCustomSettingSaveDelegate:ExecuteIfBind()
end

function GameCustomSetting:SaveCustomSettingForTravelToMap()
  self:SaveCustomCommonSetting()
end

function GameCustomSetting:GetCustomSetting(CustomSettingID)
  local SettingInfo
  if self._customUserSetting then
    SettingInfo = self._customUserSetting[CustomSettingID]
  end
  if not SettingInfo and self._customCommonSetting then
    SettingInfo = self._customCommonSetting[CustomSettingID]
  end
  if not SettingInfo then
    _SP.Logger.Log("GameCustomSetting:GetCustomSetting CustomSettingID invalid. CustomSettingID: %s", tostring(CustomSettingID))
    return nil
  end
  return SettingInfo.value
end

function GameCustomSetting:GetCustomSettingInfo(CustomSettingID)
  if not self._customUserSetting then
    _SP.Logger.Log("GameCustomSetting:GetCustomSetting CustomUserSetting invalid. CustomSettingID: %s", tostring(CustomSettingID))
    return nil
  end
  local SettingInfo = self._customUserSetting[CustomSettingID]
  if not SettingInfo and self._customCommonSetting then
    SettingInfo = self._customCommonSetting[CustomSettingID]
  end
  if not SettingInfo then
    _SP.Logger.Log("GameCustomSetting:GetCustomSettingInfo CustomSettingID invalid. CustomSettingID: %s", tostring(CustomSettingID))
    return nil
  end
  return SettingInfo
end

function GameCustomSetting:GetAllCustomUserSettingConst()
  return _SP.SPUtil.MakeDeepConst(self._customUserSetting)
end

function GameCustomSetting:GetAllCustomCommonSettingConst()
  return _SP.SPUtil.MakeDeepConst(self._customCommonSetting)
end

function GameCustomSetting:SetCustomSettingCacheOnly(CustomSettingID, Value)
  self._customSettingCacheOnly[CustomSettingID] = Value
  self._onGameCustomSettingChangedDelegate:Broadcast({CustomSettingID})
end

function GameCustomSetting:GetCustomSettingCacheOnly(CustomSettingID)
  return self._customSettingCacheOnly[CustomSettingID]
end

function GameCustomSetting:GetAllCustomSettingCacheOnlyConst()
  return _SP.SPUtil.MakeDeepConst(self._customSettingCacheOnly)
end

function GameCustomSetting:IsInitCustomCommonSetting()
  return self._bInitCustomCommonSetting
end

function GameCustomSetting:IsInitCustomUserSetting()
  return self._bInitCustomUserSetting
end

return GameCustomSetting

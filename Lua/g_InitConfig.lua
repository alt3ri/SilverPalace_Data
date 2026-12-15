local InitConfig = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")

function InitConfig:OnInitialize()
end

function InitConfig:OnUnInitialize()
end

function InitConfig:_InitCppSystemConfig(configPath)
  for key, value in pairs(configPath) do
    local GameSystem = _SP.GetSPGameSystem(UE.LoadClass(key))
    if nil ~= GameSystem then
      _SP.Logger.Log("InitConfig:_InitCppSystemConfig GameSystem : " .. tostring(key))
      if value then
        _SP.Logger.Log("InitConfig:_InitCppSystemConfig GameSystem configPath: " .. tostring(value))
        GameSystem:InitConfigPath(value)
      else
        _SP.Logger.LogWarn("InitConfig:_InitCppSystemConfig call error, configPath for key :" .. tostring(key) .. " is nil")
      end
    else
      _SP.Logger.LogWarn("InitConfig:_InitCppSystemConfig GameSystem : " .. tostring(key) .. " is nil")
    end
  end
end

function InitConfig:InitializeStartUpDevCppConfig()
  _SP.Logger.Log("InitConfig:InitializeStartUpDevCppConfig")
  self:_InitCppSystemConfig(_SP.CommonDefine.StartUpDevCppSystemConfigPath)
end

function InitConfig:InitializeCppConfig()
  _SP.Logger.Log("InitConfig:InitializeCppConfig")
  local startUpDevKeys = _SP.CommonDefine.StartUpDevCppSystemConfigPath
  for key, value in pairs(_SP.CommonDefine.GlobalCppSystemConfigPath) do
    if startUpDevKeys[key] then
      _SP.Logger.Log("InitConfig:InitializeCppConfig skip (already initialized in StartUpDev): " .. tostring(key))
    else
      local GameSystem = _SP.GetSPGameSystem(UE.LoadClass(key))
      if nil ~= GameSystem then
        _SP.Logger.Log("InitConfig:InitializeCppConfig GameSystem : " .. tostring(key))
        if value then
          _SP.Logger.Log("InitConfig:InitializeCppConfig GameSystem configPath: " .. tostring(value))
          GameSystem:InitConfigPath(value)
        else
          _SP.Logger.LogWarn("InitializeCppConfig call error ,configPath for key :" .. tostring(value) .. " is nil")
        end
      else
        _SP.Logger.LogWarn("InitConfig:InitializeCppConfig GameSystem : " .. tostring(key) .. " is nil")
      end
    end
  end
  if nil ~= _SP.CommonDefine.GameSystemPauseConfigPath then
    local Manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
    if nil ~= Manager and nil ~= Manager.InitPauseConfigPath then
      Manager:InitPauseConfigPath(_SP.CommonDefine.GameSystemPauseConfigPath)
    end
  end
end

return InitConfig

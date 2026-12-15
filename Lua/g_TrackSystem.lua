local TrackSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local json = require("Util/Json/dkjson")

function TrackSystem:OnInitialize()
  self.WroldState = nil
  self.ActionIDTable = {}
  self.LoginType = nil
  self.LoginID = nil
  self.Config = require("Global/GlobalSystem/TrackSystem/TrackConfig")
  self.bBlockTrack = UE.FTrackLibrary.GetBlockTrack()
  self.EventDataPool = _SP.BaseType.SimpleObjectPool:new({})
  self.EventDataPool:Prepare(1)
  self.bTrackSystemDebugEnabled = false
  self.bInputDeviceTrackEnabled = false
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnLeaveWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  self.TeamLevelChangeBindId = _SP.NetWork:RegisterTeamLevelChangeDelegate(self, self.OnTeamLevelChange)
  self.WorldLevelCurChangeBindId = _SP.NetWork:RegisterWorldLevelCurChangeDelegate(self, self.OnWorldLevelCurChange)
  self.InputDeviceChangedBindId = nil
  self._currentInputDevice = nil
end

function TrackSystem:OnUnInitialize()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
  self.OnWorldStateChangeHandle = nil
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnLeaveWorldStateHandle)
  self.OnLeaveWorldStateHandle = nil
  if nil ~= self.WorldLevelCurChangeBindId then
    _SP.NetWork:UnRegisterWorldLevelCurChangeDelegate(self.WorldLevelCurChangeBindId)
    self.WorldLevelCurChangeBindId = nil
  end
  if nil ~= self.InputDeviceChangedBindId and nil ~= _SP.GameSettingSystem then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedBindId)
    self.InputDeviceChangedBindId = nil
  end
  self._currentInputDevice = nil
  self.ActionIDTable = nil
  self.LoginID = nil
  for event_id, fields in pairs(self.Config.CheckCommonEvents) do
    for field, value in pairs(fields) do
      if false == value then
        _SP.Logger.LogFormat("TrackSystem: EventID: %s, field: %s is not activated", event_id, field)
      end
    end
  end
  for event_id, category_fields in pairs(self.Config.CheckFunctionalEvents) do
    local is_activated = true
    local category, sub_category
    for field, value in pairs(category_fields) do
      if "category" == field then
        category = value[1]
      end
      if "sub_category" == field then
        sub_category = value[1]
      end
      if false == value[2] then
        is_activated = false
      end
    end
    if false == is_activated then
      _SP.Logger.LogFormat("TrackSystem: EventID: %s, category: %s, sub_category: %s is not activated", event_id, category, sub_category)
    end
  end
  self.Config = nil
  self.EventDataPool = nil
  self.WroldState = nil
end

function TrackSystem:OnPostInitialize()
  if _SP.GameSettingSystem ~= nil then
    self.InputDeviceChangedBindId = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
    self._currentInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  end
end

function TrackSystem:EnableInputDeviceTrack()
  self.bInputDeviceTrackEnabled = true
end

function TrackSystem:OnInputDeviceChanged(input_device)
  local previous_input_device = self._currentInputDevice
  self._currentInputDevice = input_device
  if self.bInputDeviceTrackEnabled then
    self:ActiveInputDeviceSwitchTrack(previous_input_device, input_device)
  end
end

function TrackSystem:OnEnterWorldState(FromWorldState, ToWorldState)
  self.WroldState = ToWorldState
end

function TrackSystem:OnLeaveWorldState(fromState, toState)
  self.WroldState = nil
end

function TrackSystem.PositionToJson(position)
  if nil == position then
    return "{}"
  end
  local json_data = string.format("{\"x\":%f,\"y\":%f,\"z\":%f}", position.X, position.Y, position.Z)
  return json_data
end

function TrackSystem.GetMilliSecond()
  return math.floor(_SP.socket.gettime() * 1000)
end

function TrackSystem:ProcessPrivacy(is_agree)
  UE.FTrackLibrary.ProcessPrivacy(is_agree, true)
end

function TrackSystem:SkipProcessPrivacy()
  UE.FTrackLibrary.ProcessPrivacy(true, false)
end

function TrackSystem:GetCurrentCharacterID()
  local role_manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= role_manager then
    return role_manager:Ca_GetCurrentCharacterID()
  end
  return nil
end

function TrackSystem:GetUniqueCharacterID()
  local role_manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil ~= role_manager then
    return role_manager:Ca_GetCurrentCharacterInstID()
  end
  return nil
end

function TrackSystem:GetCharacterPosAsJson()
  if _SP.ModuleManager.CurrentModule then
    local RoleManagerSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("RoleManager")
    if nil ~= RoleManagerSubModule then
      local position = RoleManagerSubModule:GetCharacterTransform().Translation
      return self.PositionToJson(position)
    end
  end
  return ""
end

function TrackSystem:OnTeamLevelChange(previousTeamLevel, currentTeamLevel, previousTeamExp, currentTeamExp)
  self:UpdateUserInfo(UE.ESubmitType.levelUp)
end

function TrackSystem:OnWorldLevelCurChange(previousWorldLevel, currentWorldLevel)
  self:SyncRoleDangerSnapshot()
end

function TrackSystem:UpdateUserInfo(UpdateType, RoleCTime)
  local userInfo = UE.FHeSubmitUserInfo()
  userInfo.UserId = _SP.NetWork:GetUserID()
  userInfo.UserName = _SP.NetWork:GetMainRoleName()
  userInfo.Level = _SP.NetWork:GetPlayerTeamLevel(true)
  userInfo.GameZoneId = "0"
  userInfo.GameServerId = _SP.NetWork:GetServerID()
  userInfo.GameZoneName = "0"
  userInfo.NotifyId = _SP.NetWork:GetRoleNotifyId()
  if _SP.NetWork ~= nil and nil ~= _SP.NetWork.PlayerInfo then
    userInfo.RoleId = tostring(_SP.NetWork.PlayerInfo.role_id)
  end
  if nil ~= RoleCTime then
    userInfo.RoleCTime = tostring(RoleCTime)
  else
    userInfo.RoleCTime = "0"
  end
  userInfo.Type = UpdateType
  UE.ULoginExtension.SubmitRoleData(userInfo)
end

function TrackSystem:GetRoleDangerSnapshot()
  local role_id = ""
  if _SP.NetWork ~= nil and nil ~= _SP.NetWork.PlayerInfo and nil ~= _SP.NetWork.PlayerInfo.role_id then
    role_id = tostring(_SP.NetWork.PlayerInfo.role_id)
  end
  local danger_level
  local bIsInBigWorld = false
  if _SP.ModuleManager.CurrentModule then
    local submodule = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
    if nil ~= submodule then
      bIsInBigWorld = nil ~= submodule:GetCurrentMapID() and 0 ~= submodule:GetCurrentMapID()
    end
  end
  if bIsInBigWorld and _SP.NetWork ~= nil and nil ~= _SP.NetWork.roleBaseInfo and nil ~= _SP.NetWork.roleBaseInfo.level_data then
    danger_level = tostring(_SP.NetWork.roleBaseInfo.level_data.world_level_cur or 0)
  end
  return role_id, danger_level
end

function TrackSystem:SyncRoleDangerSnapshot()
  local role_id, danger_level = self:GetRoleDangerSnapshot()
  UE.FTrackLibrary.SetRoleDangerSnapshot(role_id, danger_level or "")
end

function TrackSystem:AddCommonFields(event_data)
  event_data.user_type = "1"
  event_data.position = self:GetCharacterPosAsJson()
  event_data.character_id = tostring(self:GetCurrentCharacterID())
  event_data.character_uid = tostring(self:GetUniqueCharacterID())
  if _SP.ModuleManager.CurrentModule then
    local submodule = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
    if nil ~= submodule then
      local region_id = tostring(submodule:GetCurrentMapID())
      local region_id_str = tostring(region_id)
      event_data.scene_id = region_id_str
      event_data.mapid = string.sub(region_id_str, 1, 3)
    end
  end
  event_data.login_id = self.LoginID
  local role_id, danger_level = self:GetRoleDangerSnapshot()
  if nil ~= danger_level then
    event_data.danger_level = danger_level
  end
  event_data.role_id = role_id
  if nil ~= _SP.GameTimeClockSystem then
    local server_time = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    if nil ~= server_time then
      event_data.time = string.format("%.0f", server_time * 1000)
      if event_data.time == "nan" or event_data.time == "inf" or event_data.time == "nil" then
        _SP.Logger.LogError(string.format("TrackSystem: Invalid time value. Raw=%s", tostring(server_time)))
        event_data.time = "-1"
      end
    else
      event_data.time = "-1"
    end
  end
  return event_data
end

function TrackSystem:SyncCommonInfoToCpp(MapID)
  UE.FTrackLibrary.SetCurrentMapID(tostring(MapID))
  if self.LoginID then
    UE.FTrackLibrary.SetLoginID(self.LoginID)
  end
  self:SyncRoleDangerSnapshot()
end

local function GetActionIDTimestamp()
  if _SP.GameTimeClockSystem ~= nil then
    local server_time = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    if nil ~= server_time then
      local timestamp = math.floor(server_time * 1000 + 0.5)
      if timestamp == timestamp and timestamp ~= math.huge and timestamp ~= -math.huge then
        return timestamp
      end
    end
  end
  return os.time() * 1000
end

function TrackSystem:UpdateActionID(action_name)
  local action_id = GetActionIDTimestamp()
  local last = self.ActionIDTable[action_name]
  if nil ~= last and action_id <= last then
    action_id = last + 1
  end
  self.ActionIDTable[action_name] = action_id
  return action_id
end

function TrackSystem:GetEventDataFromPool()
  return self.EventDataPool:PopObject()
end

local function SanitizeEventDataForJson(event_id, event_data)
  if type(event_data) ~= "table" then
    return
  end
  for k, v in pairs(event_data) do
    local t = type(v)
    if "table" == t then
      local encoded = json.encode(v)
      _SP.Logger.LogError(string.format("[TrackSystem] non-scalar track field forced to string. event_id=%s field=%s value=%s", tostring(event_id), tostring(k), tostring(encoded)))
      event_data[k] = encoded
    elseif "function" == t or "userdata" == t or "thread" == t then
      _SP.Logger.LogError(string.format("[TrackSystem] unsupported track field type forced to string. event_id=%s field=%s type=%s", tostring(event_id), tostring(k), t))
      event_data[k] = tostring(v)
    end
  end
end

function TrackSystem:SetTrackSystemDebugEnabled(bEnabled)
  self.bTrackSystemDebugEnabled = bEnabled
  _SP.Logger.LogFormat("TrackSystem: Debug mode %s", bEnabled and "ENABLED" or "DISABLED")
end

function TrackSystem:DebugLogTrackEvent(event_id, event_data, event_type)
  if not self.bTrackSystemDebugEnabled then
    return
  end
  _SP.Logger.LogFormat("[TrackSystem Debug] %s Event - EventID: %s EventData: %s", event_type, tostring(event_id), json.encode(event_data))
end

function TrackSystem:GetActionID(action_name)
  if self.ActionIDTable[action_name] == nil then
    _SP.Logger.Log("TrackSystem:GetActionID action name is nil")
  end
  return self.ActionIDTable[action_name]
end

function TrackSystem:GetTrackInputDeviceType(input_device)
  if 1 == input_device or 2 == input_device then
    return tostring(input_device)
  end
  return nil
end

function TrackSystem:ActiveInputDeviceSwitchTrack(type_before, input_device)
  local current_type = self:GetTrackInputDeviceType(input_device)
  if nil == current_type then
    return
  end
  local before_type = ""
  if nil ~= type_before then
    before_type = self:GetTrackInputDeviceType(type_before)
    if nil == before_type or before_type == current_type then
      return
    end
  end
  local event_data = self:GetEventDataFromPool()
  event_data.type_before = before_type
  event_data.type = current_type
  self:ActiveFunctionalTrack(self.Config.Event_ID.User_Event, self.Config.CategoryType.Device_Switch, self.Config.SubCategoryType.Device_Switch, event_data)
end

function TrackSystem:ActiveLoginInputDeviceTrack()
  if _SP.GameSettingSystem == nil then
    return
  end
  local current_input_device = _SP.GameSettingSystem:GetCurrentInputDevice()
  self._currentInputDevice = current_input_device
  self:ActiveInputDeviceSwitchTrack(nil, current_input_device)
  self:EnableInputDeviceTrack()
end

function TrackSystem:ActiveFunctionalTrack(event_id, category, subcategory, event_data)
  if self.bBlockTrack then
    return
  end
  if nil ~= event_id and nil ~= event_data then
    if nil ~= category then
      event_data.category = category
    else
      _SP.Logger.LogError("TrackSystem:ActiveFunctionalTrack, Category is nil")
      self.EventDataPool:PushObject(event_data)
      return
    end
    if nil ~= subcategory then
      event_data.sub_category = subcategory
    else
      _SP.Logger.LogError("TrackSystem:ActiveFunctionalTrack, SubCategory is nil")
      self.EventDataPool:PushObject(event_data)
      return
    end
    self:AddCommonFields(event_data)
    SanitizeEventDataForJson(event_id, event_data)
    local extra_data = json.encode(event_data)
    self:DebugLogTrackEvent(event_id, event_data, "Functional")
    UE.FTrackLibrary.ActiveTrackEvent(event_id, extra_data)
    if nil ~= self.Config.CheckCommonEvents[event_id] then
      for field, _ in pairs(event_data) do
        if self.Config.CheckCommonEvents[event_id][field] == false then
          self.Config.CheckCommonEvents[event_id][field] = true
        end
      end
    end
    if nil ~= self.Config.CheckFunctionalEvents[event_id] then
      for field, value in pairs(event_data) do
        local field_config = self.Config.CheckFunctionalEvents[event_id][field]
        if nil ~= field_config and field_config[1] == value then
          self.Config.CheckFunctionalEvents[event_id][field][2] = true
        end
      end
    end
    self.EventDataPool:PushObject(event_data)
  end
end

function TrackSystem:ActiveCommonTrack(event_id, event_data)
  if self.bBlockTrack then
    return
  end
  if nil ~= event_id and nil ~= event_data then
    self:AddCommonFields(event_data)
    SanitizeEventDataForJson(event_id, event_data)
    UE.FTrackLibrary.ActiveTrackEvent(event_id, json.encode(event_data))
    self:DebugLogTrackEvent(event_id, event_data, "Common")
    if nil ~= self.Config.CheckCommonEvents[event_id] then
      for field, _ in pairs(event_data) do
        if self.Config.CheckCommonEvents[event_id][field] == false then
          self.Config.CheckCommonEvents[event_id][field] = true
        end
      end
    end
    self.EventDataPool:PushObject(event_data)
  end
end

function TrackSystem:ActiveAppLifecycleTrack(event_data, load_step, interval)
  if self.bBlockTrack then
    return
  end
  event_data.load_step = load_step
  event_data.load_interval_step = interval
  event_data.login_account_type = self.LoginType
  event_data.union_id = _SP.NetWork:GetUserID()
  if _SP.VersionUpdateManager ~= nil then
    event_data.game_force_version = _SP.CPPUtil.GetLastestVersion()
    local currentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
    local versionSM = currentModule and currentModule.SubModules and currentModule.SubModules.VersionUpdate
    if versionSM then
      local versionSystem = versionSM.SubSystems and versionSM.SubSystems.VersionUpdate
      if versionSystem then
        event_data.download_game_version = versionSystem:GetTargetVersion()
      end
    else
      _SP.Logger.LogWarn("TrackSystem:ActiveAppLifecycleTrack VersionUpdate SubModule not available, skip download_game_version")
    end
  end
  self:ActiveCommonTrack(self.Config.Event_ID.App_Lifecycle, event_data)
end

function TrackSystem:GetCommonInfo()
  return UE.FTrackLibrary.GetCommonInfo()
end

function TrackSystem:GetDecodedCommonInfo()
  return json.decode(self:GetCommonInfo())
end

local PC, IOS, ANDROID, PS5 = "pc", "ios", "android", "ps5"
local ALL = {
  PC,
  IOS,
  ANDROID,
  PS5
}
local AccountLoginDeviceFieldPlatforms = {
  device_model = ALL,
  device_cpuabi = ALL,
  device_ram = ALL,
  device_ram_avail = ALL,
  device_rom = ALL,
  device_rom_avail = ALL,
  os_version = {
    PC,
    IOS,
    ANDROID
  },
  gpu_renderer = {
    PC,
    ANDROID,
    PS5
  },
  sdk_version = {
    PC,
    ANDROID,
    PS5
  },
  is_virtual_machine = {PC, PS5},
  mac_address = {PC, PS5},
  machine_guid = {PC, PS5},
  hesdk_login_sessionid = {IOS, ANDROID},
  device_current_user_name = {PC},
  device_ram_frequency = {PC},
  device_ram_gen = {PC},
  device_role = {PC},
  bios_date = {PC},
  bios_mode = {PC},
  bios_vendor = {PC},
  bios_version = {PC},
  device_board_manu_facturer = {PC},
  device_board_product_name = {PC},
  device_board_uuid = {PC},
  gpu_ram = {PC},
  gpu_ram_avail = {PC},
  haid = {IOS},
  haid_last = {IOS},
  haid_version = {IOS},
  device_cpu = {ANDROID},
  device_name = {ANDROID},
  gpu_vendor = {ANDROID},
  gpu_version = {ANDROID},
  gsp_oaid = {ANDROID},
  hesdk_versioncode = {ANDROID}
}
local AccountLoginDeviceFields = {
  [PC] = {},
  [IOS] = {},
  [ANDROID] = {},
  [PS5] = {}
}
for field, platforms in pairs(AccountLoginDeviceFieldPlatforms) do
  for _, os_name in ipairs(platforms) do
    table.insert(AccountLoginDeviceFields[os_name], field)
  end
end

local function GetAccountLoginOsName(plat_id)
  local plat = _SP.MsgEnum.EnmPlatID
  if plat_id == plat.ENM_PID_IOS then
    return IOS
  end
  if plat_id == plat.ENM_PID_ANDROID then
    return ANDROID
  end
  if plat_id == plat.ENM_PID_PSN then
    return PS5
  end
  return PC
end

local AccountLoginDeviceCommonInfoFields = {
  device_cpuabi = "cup_abi",
  device_ram = "totalRAMSize",
  device_ram_avail = "availRAMSize",
  device_rom = "totalROMSize",
  device_rom_avail = "availROMSize"
}

local function GetAccountLoginDeviceField(common_info, field, os_name)
  local key = AccountLoginDeviceCommonInfoFields[field]
  local value = key and common_info[key]
  if nil == value or value == json.null or "" == value then
    return common_info[field]
  end
  if os_name == ANDROID and "device_cpuabi" ~= field then
    if type(value) == "string" then
      value = tonumber((value:gsub(",", "")))
    end
    if type(value) ~= "number" or value < 0 or value ~= value or value == math.huge then
      return nil
    end
    return string.format("%.2f", value / 1000 / 1000 / 1000)
  end
  return value
end

function TrackSystem:BuildAccountLoginTrackInfo(common_info, plat_id)
  local os_name = GetAccountLoginOsName(plat_id)
  if type(common_info) ~= "table" then
    _SP.Logger.LogError("TrackSystem: invalid account login common_info, os=" .. os_name)
    common_info = {}
  end
  local device_info = {os = os_name}
  for _, field in ipairs(AccountLoginDeviceFields[os_name]) do
    device_info[field] = GetAccountLoginDeviceField(common_info, field, os_name)
  end
  return common_info.ip or "", common_info.ipv6 or "", json.encode(device_info)
end

function TrackSystem:GetDcPlatform()
  return UE.FTrackLibrary.GetDcPlatform()
end

function TrackSystem:GetDeviceUdid()
  return UE.FTrackLibrary.GetDeviceUdid()
end

function TrackSystem:TestActiveTrackEvent()
  local event_id = "app_lifecycle"
  local event_data = {load_step = "400", key2 = "value2"}
  self:ActiveCommonTrack(event_id, event_data)
end

function TrackSystem:GetGameState()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  local GameState = self.Config.WorldStateToGameState[WorldState]
  if nil == GameState then
    GameState = self.Config.GameState.Other
  end
  return self.Config.GameStateEnum[GameState]
end

return TrackSystem

local GameMainModuleBase = {}
GameMainModuleBase.SystemPreloadTrackType = {MainModuleName = 1, WaitingCount = 2}
GameMainModuleBase.MainModuleConfig = _SP.MakeClass("Module/ModuleBase/GameMainModuleConfigBase"):New()
GameMainModuleBase.SubModuleListConfig = _SP.MakeClass("Module/ModuleBase/GameMainModuleSubModuleListBase"):New()
local GameSubModuleLoaderClass = require("Module/ModuleBase/GameSubModuleLoader")
local GameSubModuleUnLoaderClass = require("Module/ModuleBase/GameSubModuleUnLoader")
GameMainModuleBase.SubModuleLoadPhase = GameSubModuleLoaderClass.LoadPhase
GameMainModuleBase.SubModuleUnLoadPhase = GameSubModuleUnLoaderClass.UnLoadPhase

function GameMainModuleBase:OnConstruct_MainModuleBase(FromModule, ToModule, MainModulePath)
  self.bIsActive = true
  self:OnConstruct(FromModule, ToModule)
  self:OnMainModuleBaseConstruct(FromModule, ToModule, MainModulePath)
end

function GameMainModuleBase:OnMainModuleBaseConstruct(FromModule, ToModule, MainModulePath)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnMainModuleBaseConstruct Start Module : " .. tostring(MainModulePath))
  self.MainModulePath = MainModulePath
  self.ModuleType = ToModule
  self.EventDispatcher = _SP.DeclarationUtil.EventDispatcher()
  self.EventDispatcher:OnInitialize(false, "GameMainModuleBase")
  self.OnConstructOverDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSwitchModuleGroupOverDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SubModules = {}
  self.SubModuleGroupInfo = {}
  self._load_source_map = {}
  self._loader_pool = {}
  self._loading_list = {}
  self._loading_map = {}
  self._load_start_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._load_phase_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._load_finish_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._unloader_pool = {}
  self._unloading_list = {}
  self._unloading_map = {}
  self._unload_start_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._unload_phase_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._unload_finish_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.WaitingList_ConstructSubModule = _SP.DeclarationUtil.WaitingList(self.MainModulePath .. " ConstructSubModule")
  self.WaitingList_ConstructSubModule.Delegate_OnWaitingListOverCallBack:Bind(self, self.OnAllSubModuleConstructOver)
  self.WaitingList_InitializeSubModuleNetworkData = _SP.DeclarationUtil.WaitingList(self.MainModulePath .. " InitializeSubModuleNetworkData")
  self.WaitingList_InitializeSubModuleNetworkData:BindCallBack(self, self.OnNetworkDataInitializeOver)
  self.WaitingList_SubModuleInitialize = _SP.DeclarationUtil.WaitingList(self.MainModulePath .. " SubModuleInitialize")
  self.WaitingList_SubModuleInitialize:BindCallBack(self, self.OnAllSubModuleInitializeOver)
  self.WaitingList_OnActiveSubModule = _SP.DeclarationUtil.WaitingList(self.MainModulePath .. " OnActiveSubModule")
  self.WaitingList_OnActiveSubModule:BindCallBack(self, self.OnAllSubModuleActiveOver)
  self.WaitingList_ClearSubModule = _SP.DeclarationUtil.WaitingList(self.MainModulePath .. " OnClearSubModule")
  self.WaitingList_ClearSubModule:BindCallBack(self, self.OnClearAllSubModuleOver)
  self:CollectSubModule(self.SubModules)
  _SP.LuaCoreTicker:ResetTickToModule_Module(self)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnMainModuleBaseConstruct Finish Module : " .. tostring(MainModulePath))
end

function GameMainModuleBase:OnConstruct(FromModule, ToModule)
  _SP.Logger.LogWarn("GameMainModuleBase:OnConstruct Please override OnConstruct function in mainmodule CurrentModule : %s", tostring(self.MainModulePath))
end

function GameMainModuleBase:CollectSubModule(SubModules)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:CollectSubModule Start")
  for i = 1, #self.SubModuleListConfig.value do
    local configItem = self.SubModuleListConfig.value[i]
    local Group = configItem.SubModuleGroup or "Default"
    local bCollectSubModule = self:CheckSubModuleShouldConstructOnLoading(configItem)
    if true == bCollectSubModule then
      self.SubModuleGroupInfo[Group] = self.SubModuleGroupInfo[Group] or {}
      table.insert(self.SubModuleGroupInfo[Group], configItem.SubModuleName)
      SubModules[configItem.SubModuleName] = self:CreateSubModule(configItem.SubModulePath, self.MainModuleConfig, self.WaitingList_ConstructSubModule, configItem.SubModuleName)
    end
  end
  self.WaitingList_ConstructSubModule:StartCheck()
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:CollectSubModule Finish")
end

function GameMainModuleBase:CreateSubModule(SubModulePath, MainModuleConfig, WaitingList, SubModuleName, SystemGroupSwitcherHandle)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:CreateSubModule Start SubModulePath : " .. tostring(SubModulePath))
  local SubModuleClass = _SP.LuaClass_CustomConstruct(require(SubModulePath), "OnConstruct_SubModuleBase")
  local SubModule = SubModuleClass.New(MainModuleConfig, SubModulePath, self, WaitingList)
  SubModule.SubModuleName = SubModuleName
  if nil ~= SystemGroupSwitcherHandle then
    SubModule:OnSystemFunctionConstruct_SubModuleBase(SystemGroupSwitcherHandle:GetSystemParamsBySubModuleName(SubModuleName), WaitingList)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:CreateSubModule Finish SubModulePath : " .. tostring(SubModulePath))
  return SubModule
end

function GameMainModuleBase:CheckSubModuleShouldConstructOnLoading(ConfigItem)
  local Group = ConfigItem.SubModuleGroup or "Default"
  local bCollectSubModule = false
  if "Default" == Group then
    bCollectSubModule = true
  end
  if ConfigItem.bIsPermanent == true then
    bCollectSubModule = true
  end
  local arr = self:GetDefaultInitializeSubModuleGroup()
  for i = 1, #arr do
    if ConfigItem.SubModuleGroup == arr[i] then
      bCollectSubModule = true
    end
  end
  return bCollectSubModule
end

function GameMainModuleBase:GetDefaultInitializeSubModuleGroup()
  return {}
end

function GameMainModuleBase:OnAllSubModuleConstructOver()
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnAllSubModuleConstructOver Start SubModulePath")
  self.OnConstructOverDelegate:Broadcast(self.ModuleType)
  if self:IsMainModuleInitializeBySelf() == true then
    self:OnInitialize_MainModuleBase()
  elseif _SP.SceneManager ~= nil then
    _SP.SceneManager:OnMainModuleSwitchOver()
  end
  self.WaitingList_ConstructSubModule:StopCheck()
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnAllSubModuleConstructOver Finish SubModulePath")
end

function GameMainModuleBase:OnInitializeNetworkData_MainModuleBase()
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnInitializeNetworkData_MainModuleBase Start MainModulePath : %s", tostring(self.MainModulePath))
  for i = 1, #self.SubModuleListConfig.value do
    local configItem = self.SubModuleListConfig.value[i]
    local SubModuleName = configItem.SubModuleName
    if self.SubModules[SubModuleName] ~= nil then
      self.SubModules[SubModuleName]:OnInitializeNetworkData_SubModuleBase(self.WaitingList_InitializeSubModuleNetworkData)
    end
  end
  self.WaitingList_InitializeSubModuleNetworkData:StartCheck()
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnInitializeNetworkData_MainModuleBase Finish MainModulePath : %s", tostring(self.MainModulePath))
end

function GameMainModuleBase:OnNetworkDataInitializeOver()
  self.WaitingList_InitializeSubModuleNetworkData:StopCheck()
  _SP.ModuleManager:OnMainModuleNetworkDataInitializeOver()
end

function GameMainModuleBase:OnInitialize_MainModuleBase()
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnInitialize_MainModuleBase Start MainModulePath : %s", tostring(self.MainModulePath))
  self._system_preload_registered_base = self.WaitingList_SubModuleInitialize:GetRegisteredCount()
  for i = 1, #self.SubModuleListConfig.value do
    local configItem = self.SubModuleListConfig.value[i]
    local SubModuleName = configItem.SubModuleName
    if self.SubModules[SubModuleName] ~= nil then
      self.SubModules[SubModuleName]:OnInitialize_SubModuleBase(self.MainModuleConfig, self.WaitingList_SubModuleInitialize)
    end
  end
  self:OnInitialize(self.MainModuleConfig)
  self.WaitingList_SubModuleInitialize:StartCheck()
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnInitialize_MainModuleBase Finish MainModulePath : %s", tostring(self.MainModulePath))
end

function GameMainModuleBase:OnInitialize(MainModuleConfig)
end

function GameMainModuleBase:OnAllSubModuleInitializeOver()
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnAllSubModuleInitializeOver Start MainModulePath : %s", tostring(self.MainModulePath))
  self.WaitingList_SubModuleInitialize:StopCheck()
  self:ActiveDefaultSubModuleGroup()
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnAllSubModuleInitializeOver Finish MainModulePath : %s", tostring(self.MainModulePath))
end

function GameMainModuleBase:SendSystemPreloadTrack(TrackType)
  if _SP.TrackSystem == nil or nil == _SP.TrackSystem.Config then
    return
  end
  local track_event = {}
  local SubCategoryType
  if TrackType == self.SystemPreloadTrackType.MainModuleName then
    SubCategoryType = _SP.TrackSystem.Config.SubCategoryType.System_Preload
    track_event.system_num = tostring(_SP.FindValueKeyInTbl(_SP.CommonDefine.ModuleType, self.ModuleType) or self.MainModulePath)
  elseif TrackType == self.SystemPreloadTrackType.WaitingCount then
    SubCategoryType = _SP.TrackSystem.Config.SubCategoryType.System_Preload_End
    local RegisteredCount = self.WaitingList_SubModuleInitialize:GetRegisteredCount()
    local RegisteredBase = self._system_preload_registered_base or 0
    local WaitingCount = RegisteredCount - RegisteredBase
    if WaitingCount < 0 then
      WaitingCount = 0
    end
    track_event.system_num = WaitingCount
    self._system_preload_registered_base = nil
  else
    return
  end
  track_event.scene_switch_id = nil ~= _SP.SceneManager and nil ~= _SP.SceneManager.CurrentSwitcher and nil ~= _SP.SceneManager.CurrentSwitcher.LoadingInfo and _SP.SceneManager.CurrentSwitcher.LoadingInfo.SceneSwitchID or nil
  track_event.result = 0
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.User_Event, _SP.TrackSystem.Config.CategoryType.Scene_Switch, SubCategoryType, track_event)
end

function GameMainModuleBase:ActiveDefaultSubModuleGroup()
  self:ActiveSubModuleGroupItems("Default", self.WaitingList_OnActiveSubModule, false)
  local arr = self:GetDefaultInitializeSubModuleGroup()
  for i = 1, #arr do
    self:ActiveSubModuleGroupItems(arr[i], self.WaitingList_OnActiveSubModule, false)
  end
  self.WaitingList_OnActiveSubModule:StartCheck()
end

function GameMainModuleBase:OnAllSubModuleActiveOver()
  _SP.ModuleManager:OnMainModuleInitializeOver()
  self.WaitingList_OnActiveSubModule:StopCheck()
end

function GameMainModuleBase:ClearAllSubModule()
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ClearAllSubModule Start MainModulePath : %s", tostring(self.MainModulePath))
  local SubModuleCount = #self.SubModuleListConfig.value
  for i = 1, SubModuleCount do
    local configItem = self.SubModuleListConfig.value[SubModuleCount - i + 1]
    self:ClearSubModule(configItem.SubModuleName, self.WaitingList_ClearSubModule, false)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ClearAllSubModule Finish MainModulePath : %s", tostring(self.MainModulePath))
  self:OnClearAllSubModuleOver()
end

function GameMainModuleBase:OnClearAllSubModuleOver()
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnClearAllSubModuleOver Start MainModulePath : %s", tostring(self.MainModulePath))
  self.WaitingList_ClearSubModule:UnBindCallBack()
  local SubModuleCount = #self.SubModuleListConfig.value
  for i = 1, SubModuleCount do
    local configItem = self.SubModuleListConfig.value[SubModuleCount - i + 1]
    local TargetSubModule = self:GetSubModule(configItem.SubModuleName)
    if nil ~= TargetSubModule then
      TargetSubModule:OnUnInitialize_SubModuleBase(self.MainModuleConfig)
    end
  end
  self:OnUnInitialize()
  _SP.ModuleManager:OnMainModuleUnInitializeOver()
  self.SubModules = {}
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnClearAllSubModuleOver Finish MainModulePath : %s", tostring(self.MainModulePath))
end

function GameMainModuleBase:GetMainModuleConfig()
  return self.MainModuleConfig
end

function GameMainModuleBase:GetSubModule(SubModuleName)
  if self.SubModules ~= nil and self.SubModules[SubModuleName] ~= nil then
    return self.SubModules[SubModuleName]
  end
  return nil
end

function GameMainModuleBase:IsSubModuleStable(SubModuleName)
  return self:GetSubModule(SubModuleName) ~= nil and not self:IsSubModuleLoading(SubModuleName) and not self:IsSubModuleUnLoading(SubModuleName)
end

function GameMainModuleBase:IsMainModuleInitializeBySelf()
  return false
end

function GameMainModuleBase:GetModuleType()
  return self.ModuleType
end

function GameMainModuleBase:OnCoreTick_MainModuleBase(DeltaTime)
  self.WaitingList_ConstructSubModule:CheckAndExecuteWaitingList()
  self.WaitingList_SubModuleInitialize:CheckAndExecuteWaitingList()
  self.WaitingList_OnActiveSubModule:CheckAndExecuteWaitingList()
  self.WaitingList_ClearSubModule:CheckAndExecuteWaitingList()
  self.WaitingList_InitializeSubModuleNetworkData:CheckAndExecuteWaitingList()
  if self.CurrentSubModuleGroupSwitcher ~= nil then
    self.CurrentSubModuleGroupSwitcher:OnCoreTick(DeltaTime)
  end
  for i = #self._loading_list, 1, -1 do
    self._loading_list[i]:Tick(DeltaTime)
  end
  for i = #self._unloading_list, 1, -1 do
    self._unloading_list[i]:Tick(DeltaTime)
  end
  if self:NeedAutoTickMainModule() then
    self:OnCoreTick(DeltaTime)
  end
end

function GameMainModuleBase:OnCoreTick(DeltaTime)
end

function GameMainModuleBase:NeedAutoTickMainModule()
  return false
end

function GameMainModuleBase:OnUnInitialize()
  _SP.Logger.LogWarn("GameMainModuleBase:OnUnInitialize Please override OnUnInitialize function in mainmodule")
end

function GameMainModuleBase:OnUnInitialize_MainModuleBase()
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnUnInitialize_MainModuleBase Start")
  self._system_preload_registered_base = nil
  self.bIsActive = false
  self:ClearAllSubModule()
  _SP.LuaCoreTicker:ResetTickData_Module()
  self.WaitingList_ConstructSubModule:UnBindCallBack()
  self.WaitingList_SubModuleInitialize:UnBindCallBack()
  self.WaitingList_ClearSubModule:UnBindCallBack()
  self.WaitingList_OnActiveSubModule:UnBindCallBack()
  self.WaitingList_InitializeSubModuleNetworkData:UnBindCallBack()
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:OnUnInitialize_MainModuleBase Finish")
end

function GameMainModuleBase:ConstructSubModuleGroupItems(GroupName, WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ConstructSubModuleGroupItems Start GroupName : %s ", GroupName)
  local GroupSubModuleList = self:FindGroupSubModuleNameList(GroupName)
  for i = 1, #GroupSubModuleList do
    local SubModuleName = GroupSubModuleList[i]
    self:ConstructSubModule(SubModuleName, WaitingList)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ConstructSubModuleGroupItems Finish GroupName : %s ", GroupName)
end

function GameMainModuleBase:ConstructSubModule(SubModuleName, WaitingList, SystemGroupSwitcherHandle)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ConstructSubModule Start SubModuleName : %s ", SubModuleName)
  local SubModuleConfig = self:FindSubModuleConfig(SubModuleName)
  if SubModuleConfig.bIsPermanent ~= true then
    local Group = SubModuleConfig.SubModuleGroup or "Default"
    self.SubModuleGroupInfo[Group] = self.SubModuleGroupInfo[Group] or {}
    table.insert(self.SubModuleGroupInfo[Group], SubModuleConfig.SubModuleName)
    self.SubModules[SubModuleName] = self:CreateSubModule(SubModuleConfig.SubModulePath, self.MainModuleConfig, WaitingList, SubModuleConfig.SubModuleName, SystemGroupSwitcherHandle)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ConstructSubModule Finish SubModuleName : %s ", SubModuleName)
end

function GameMainModuleBase:InitializeSubModuleGroupNetworkDataItems(GroupName, WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:InitializeSubModuleGroupNetworkDataItems Start GroupName : %s ", GroupName)
  local GroupSubModuleList = self:FindGroupSubModuleNameList(GroupName)
  for i = 1, #GroupSubModuleList do
    local SubModuleName = GroupSubModuleList[i]
    self:InitializeSubModuleNetworkData(SubModuleName, WaitingList)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:InitializeSubModuleGroupNetworkDataItems Finish GroupName : %s ", GroupName)
end

function GameMainModuleBase:InitializeSubModuleNetworkData(SubModuleName, WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:InitializeSubModuleNetworkData Start SubModuleName : %s ", SubModuleName)
  local SubModule = self.SubModules[SubModuleName]
  local SubModuleConfig = self:FindSubModuleConfig(SubModuleName)
  if nil ~= SubModule and nil ~= SubModuleConfig and SubModuleConfig.bIsPermanent ~= true then
    SubModule:OnInitializeNetworkData_SubModuleBase(WaitingList)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:InitializeSubModuleNetworkData Finish SubModuleName : %s ", SubModuleName)
end

function GameMainModuleBase:InitializeSubModuleGroupItems(GroupName, WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:InitializeSubModuleGroupItems Start GroupName : %s ", GroupName)
  local GroupSubModuleList = self:FindGroupSubModuleNameList(GroupName)
  for i = 1, #GroupSubModuleList do
    local SubModuleName = GroupSubModuleList[i]
    self:InitializeSubModule(SubModuleName, WaitingList)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:InitializeSubModuleGroupItems Finish GroupName : %s ", GroupName)
end

function GameMainModuleBase:InitializeSubModule(SubModuleName, WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:InitializeSubModule Start SubModuleName : %s ", SubModuleName)
  local SubModule = self.SubModules[SubModuleName]
  local SubModuleConfig = self:FindSubModuleConfig(SubModuleName)
  if nil ~= SubModule and nil ~= SubModuleConfig and SubModuleConfig.bIsPermanent ~= true then
    SubModule:OnInitialize_SubModuleBase(self.MainModuleConfig, WaitingList)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:InitializeSubModule Finish SubModuleName : %s ", SubModuleName)
end

function GameMainModuleBase:ActiveSubModuleGroupItems(GroupName, WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ActiveSubModuleGroupItems Start GroupName : %s ", GroupName)
  local GroupSubModuleList = self:FindGroupSubModuleNameList(GroupName)
  for i = 1, #GroupSubModuleList do
    local SubModuleName = GroupSubModuleList[i]
    self:ActiveSubModule(SubModuleName, WaitingList)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ActiveSubModuleGroupItems Finish GroupName : %s ", GroupName)
end

function GameMainModuleBase:ActiveSubModule(SubModuleName, WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ActiveSubModule Start SubModuleName : %s ", SubModuleName)
  local SubModule = self.SubModules[SubModuleName]
  if nil ~= SubModule then
    SubModule:OnSubModuleActive_SubModuleBase(WaitingList)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ActiveSubModule Finish SubModuleName : %s ", SubModuleName)
end

function GameMainModuleBase:ClearSubModuleGroupItems(GroupName, WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ClearSubModuleGroupItems Start GroupName : %s ", GroupName)
  local GroupList = self.SubModuleGroupInfo[GroupName] or {}
  for i = 1, #GroupList do
    local SubModuleName = GroupList[i]
    self:ClearSubModule(SubModuleName, WaitingList)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ClearSubModuleGroupItems Finish GroupName : %s ", GroupName)
end

function GameMainModuleBase:ClearSubModule(SubModuleName, WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ClearSubModule Start SubModuleName : %s ", SubModuleName)
  local SubModule = self.SubModules[SubModuleName]
  if nil ~= SubModule then
    SubModule:OnSubModuleClear_SubModuleBase(WaitingList)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:ClearSubModule Finish SubModuleName : %s ", SubModuleName)
end

function GameMainModuleBase:UnInitializeSubModuleGroupItems(GroupName, WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:UnInitializeSubModuleGroupItems Start GroupName : %s ", GroupName)
  local GroupList = _SP.CopyTable(self.SubModuleGroupInfo[GroupName] or {}, {})
  local Length = #GroupList
  for index = 1, Length do
    local SubModuleName = GroupList[index]
    self:UnInitializeSubModule(SubModuleName, WaitingList)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:UnInitializeSubModuleGroupItems Finish GroupName : %s ", GroupName)
end

function GameMainModuleBase:UnInitializeSubModule(SubModuleName, WaitingList)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:UnInitializeSubModule Start SubModuleName : %s ", SubModuleName)
  local SubModule = self.SubModules[SubModuleName]
  local SubModuleConfig = self:FindSubModuleConfig(SubModuleName)
  if nil ~= SubModule and nil ~= SubModuleConfig and SubModuleConfig.bIsPermanent ~= true then
    SubModule:OnUnInitialize_SubModuleBase(self.MainModuleConfig, WaitingList)
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:UnInitializeSubModule Finish SubModuleName : %s ", SubModuleName)
  self:RemoveTargetSubModule(SubModuleName)
end

function GameMainModuleBase:RemoveTargetSubModule(SubModuleName)
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:RemoveTargetSubModule Start SubModuleName : %s ", SubModuleName)
  local Config = self:FindSubModuleConfig(SubModuleName)
  if nil ~= Config then
    local GroupName = Config.SubModuleGroup or "Default"
    local GroupInfo = self.SubModuleGroupInfo[GroupName] or {}
    local index
    for k, v in pairs(GroupInfo) do
      if v == SubModuleName then
        index = k
      end
    end
    if nil ~= index then
      table.remove(self.SubModuleGroupInfo[GroupName], index)
    end
    if "DungeonUIModule" == SubModuleName then
      local a = 123
    end
    self.SubModules[SubModuleName] = nil
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:RemoveTargetSubModule Finish SubModuleName : %s ", SubModuleName)
end

function GameMainModuleBase:FindSubModuleConfig(SubModuleName)
  for k, v in pairs(self.SubModuleListConfig.value) do
    if v.SubModuleName == SubModuleName then
      return v
    end
  end
end

function GameMainModuleBase:FindGroupSubModuleNameList(GroupName)
  local retArr = {}
  for k, v in pairs(self.SubModuleListConfig.value) do
    local Group = v.SubModuleGroup or "Default"
    if Group == GroupName then
      table.insert(retArr, v.SubModuleName)
    end
  end
  return retArr
end

function GameMainModuleBase:GetProfileTag(SubModuleName)
  local profileTag = "LuaTick_"
  local mainModuleName = self.MainModulePath
  mainModuleName = mainModuleName:match("([^/]+)$")
  mainModuleName = mainModuleName:gsub("MainModule_", "")
  profileTag = profileTag .. mainModuleName .. "_" .. SubModuleName
  return profileTag
end

function GameMainModuleBase:_AddLoadSource(sub_module_name, source)
  local source_list = self._load_source_map[sub_module_name]
  if nil == source_list then
    source_list = {}
    self._load_source_map[sub_module_name] = source_list
  end
  if type(source) ~= "string" then
    _SP.Logger.LogWarn("GameMainModuleBase:_AddLoadSource: Invalid load source = %s", tostring(source))
    return false, #source_list
  end
  local found = false
  for _, existing_source in ipairs(source_list) do
    if existing_source == source then
      found = true
      break
    end
  end
  if not found then
    source_list[#source_list + 1] = source
  end
  return not found, #source_list
end

function GameMainModuleBase:ExchangeLoadSource(sub_module_name, source_before, source_after)
  local source_list = self._load_source_map[sub_module_name]
  if nil == source_list then
    return false
  end
  if type(source_before) ~= "string" then
    _SP.Logger.LogWarn("GameMainModuleBase:ExchangeLoadSource: Invalid load source_before = %s", tostring(source_before))
    return false
  end
  if type(source_after) ~= "string" then
    _SP.Logger.LogWarn("GameMainModuleBase:ExchangeLoadSource: Invalid load source_after = %s", tostring(source_after))
    return false
  end
  for index, existing_source in ipairs(source_list) do
    if existing_source == source_before then
      source_list[index] = source_after
      return true
    end
  end
  return false
end

function GameMainModuleBase:_BorrowSubModuleLoader()
  if #self._loader_pool > 0 then
    return table.remove(self._loader_pool)
  else
    return GameSubModuleLoaderClass.New(self)
  end
end

function GameMainModuleBase:_ReturnSubModuleLoader(loader)
  self._loader_pool[#self._loader_pool + 1] = loader
end

function GameMainModuleBase:_OnLoaderStart(loader)
  table.insert(self._loading_list, 1, loader)
  for _, sub_module_name in ipairs(loader:GetSubModuleNames()) do
    self._loading_map[sub_module_name] = loader
    self._load_start_delegate:Broadcast(sub_module_name)
  end
end

function GameMainModuleBase:_OnLoaderPhaseChanged(loader, phase_from, phase_to)
  for _, sub_module_name in ipairs(loader:GetSubModuleNames()) do
    self._load_phase_changed_delegate:Broadcast(sub_module_name, phase_from, phase_to)
  end
end

function GameMainModuleBase:_OnLoaderFinished(loader)
  for index, existing_loader in ipairs(self._loading_list) do
    if existing_loader == loader then
      table.remove(self._loading_list, index)
      break
    end
  end
  for _, sub_module_name in ipairs(loader:GetSubModuleNames()) do
    self._loading_map[sub_module_name] = nil
    self._load_finish_delegate:Broadcast(sub_module_name, self:GetSubModule(sub_module_name))
    if self:GetSubModuleReferenceCount(sub_module_name) < 1 and not self:IsSubModuleUnLoading(sub_module_name) then
      local unloader = self:_BorrowSubModuleUnLoader()
      if not unloader:UnLoad(sub_module_name) then
        self:_ReturnSubModuleUnLoader(unloader)
      end
    end
  end
  self:_ReturnSubModuleLoader(loader)
end

function GameMainModuleBase:LoadSubModule(sub_module_name, source, try)
  local start_loading = false
  if not self:_AddLoadSource(sub_module_name, source) then
    return start_loading
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:LoadSubModule: sub_module_name: %s, source: %s", tostring(sub_module_name), tostring(source))
  local loader = self:_BorrowSubModuleLoader()
  start_loading = loader:Load(sub_module_name, try)
  if not start_loading then
    self:_ReturnSubModuleLoader(loader)
  end
  return start_loading
end

function GameMainModuleBase:LoadSubModules(sub_module_names, source, try)
  local start_loading = false
  for i = #sub_module_names, 1, -1 do
    if not self:_AddLoadSource(sub_module_names[i], source) then
      table.remove(sub_module_names, i)
    end
  end
  if #sub_module_names < 1 then
    return start_loading
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:LoadSubModules: sub_module_name: { %s }, source: %s", table.concat(sub_module_names, ", "), tostring(source))
  local loader = self:_BorrowSubModuleLoader()
  start_loading = loader:LoadList(sub_module_names, try)
  if not start_loading then
    self:_ReturnSubModuleLoader(loader)
  end
  return start_loading
end

function GameMainModuleBase:LoadSubModulesBySystemFunctionController(sub_module_names, source, switcher_handle)
  local start_loading = false
  for i = #sub_module_names, 1, -1 do
    if not self:_AddLoadSource(sub_module_names[i], source) then
      table.remove(sub_module_names, i)
    end
  end
  if #sub_module_names < 1 then
    return start_loading
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:LoadSubModulesBySystemFunctionController: sub_module_name: { %s }, source: %s", table.concat(sub_module_names, ", "), tostring(source))
  local loader = self:_BorrowSubModuleLoader()
  loader:SetSystemGroupSwitcherHandle(switcher_handle)
  start_loading = loader:LoadList(sub_module_names)
  if not start_loading then
    self:_ReturnSubModuleLoader(loader)
  end
  return start_loading
end

function GameMainModuleBase:IsSubModuleLoading(sub_module_name)
  return self._loading_map ~= nil and self._loading_map[sub_module_name] ~= nil
end

function GameMainModuleBase:IsSubModuleReferenced(sub_module_name, source)
  local source_list = self._load_source_map[sub_module_name]
  if nil == source_list then
    return false
  end
  for _, existing_source in ipairs(source_list) do
    if existing_source == source then
      return true
    end
  end
  return false
end

function GameMainModuleBase:GetSubModuleReferenceCount(sub_module_name)
  local source_list = self._load_source_map[sub_module_name]
  return nil ~= source_list and #source_list or 0
end

function GameMainModuleBase:RegisterSubModuleLoadStartDelegate(lua_object, callback, ...)
  return self._load_start_delegate:Register(lua_object, callback, ...)
end

function GameMainModuleBase:UnRegisterSubModuleLoadStartDelegate(bind_id)
  self._load_start_delegate:UnRegister(bind_id)
end

function GameMainModuleBase:RegisterSubModuleLoadPhaseChangedDelegate(lua_object, callback, ...)
  return self._load_phase_changed_delegate:Register(lua_object, callback, ...)
end

function GameMainModuleBase:UnRegisterSubModuleLoadPhaseChangedDelegate(bind_id)
  self._load_phase_changed_delegate:UnRegister(bind_id)
end

function GameMainModuleBase:RegisterSubModuleLoadFinishDelegate(lua_object, callback, ...)
  return self._load_finish_delegate:Register(lua_object, callback, ...)
end

function GameMainModuleBase:UnRegisterSubModuleLoadFinishDelegate(bind_id)
  self._load_finish_delegate:UnRegister(bind_id)
end

function GameMainModuleBase:_RemoveLoadSource(sub_module_name, source)
  local found = false
  local source_list = self._load_source_map[sub_module_name]
  if nil == source_list then
    return found, 0
  end
  if type(source) ~= "string" then
    _SP.Logger.LogWarn("GameMainModuleBase:_RemoveLoadSource: Invalid load source = %s", tostring(source))
    return found, #source_list
  end
  for index = #source_list, 1, -1 do
    if source_list[index] == source then
      found = true
      table.remove(source_list, index)
    end
  end
  return found, #source_list
end

function GameMainModuleBase:_BorrowSubModuleUnLoader()
  if #self._unloader_pool > 0 then
    return table.remove(self._unloader_pool)
  else
    return GameSubModuleUnLoaderClass.New(self)
  end
end

function GameMainModuleBase:_ReturnSubModuleUnLoader(unloader)
  self._unloader_pool[#self._unloader_pool + 1] = unloader
end

function GameMainModuleBase:_OnUnLoaderStart(unloader)
  table.insert(self._unloading_list, 1, unloader)
  for _, sub_module_name in ipairs(unloader:GetSubModuleNames()) do
    self._unloading_map[sub_module_name] = unloader
    self._unload_start_delegate:Broadcast(sub_module_name)
  end
end

function GameMainModuleBase:_OnUnLoaderPhaseChanged(unloader, phase_from, phase_to)
  for _, sub_module_name in ipairs(unloader:GetSubModuleNames()) do
    self._unload_phase_changed_delegate:Broadcast(sub_module_name, phase_from, phase_to)
  end
end

function GameMainModuleBase:_OnUnLoaderFinished(unloader)
  for index, existing_unloader in ipairs(self._unloading_list) do
    if existing_unloader == unloader then
      table.remove(self._unloading_list, index)
      break
    end
  end
  for _, sub_module_name in ipairs(unloader:GetSubModuleNames()) do
    self._unloading_map[sub_module_name] = nil
    self._unload_finish_delegate:Broadcast(sub_module_name)
    if self:GetSubModuleReferenceCount(sub_module_name) > 0 and not self:IsSubModuleLoading(sub_module_name) then
      local loader = self:_BorrowSubModuleLoader()
      if not loader:Load(sub_module_name) then
        self:_ReturnSubModuleLoader(loader)
      end
    end
  end
  self:_ReturnSubModuleUnLoader(unloader)
end

function GameMainModuleBase:UnLoadSubModule(sub_module_name, source)
  local start_unloading = false
  local success, reference_count = self:_RemoveLoadSource(sub_module_name, source)
  if not success then
    return start_unloading
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:UnLoadSubModule: sub_module_name: %s, source: %s", tostring(sub_module_name), tostring(source))
  if reference_count > 0 then
    return start_unloading
  end
  local unloader = self:_BorrowSubModuleUnLoader()
  start_unloading = unloader:UnLoad(sub_module_name)
  if not start_unloading then
    self:_ReturnSubModuleUnLoader(unloader)
  end
  return start_unloading
end

function GameMainModuleBase:UnLoadSubModules(sub_module_names, source)
  local start_unloading = false
  for i = #sub_module_names, 1, -1 do
    local success, count = self:_RemoveLoadSource(sub_module_names[i], source)
    if not success or count > 0 then
      table.remove(sub_module_names, i)
    end
  end
  if #sub_module_names < 1 then
    return start_unloading
  end
  _SP.Logger.LogWithGFrameNumber("GameMainModuleBase:UnLoadSubModules: sub_module_names: { %s }, source: %s", table.concat(sub_module_names, ", "), tostring(source))
  local unloader = self:_BorrowSubModuleUnLoader()
  start_unloading = unloader:UnLoadList(sub_module_names)
  if not start_unloading then
    self:_ReturnSubModuleUnLoader(unloader)
  end
  return start_unloading
end

function GameMainModuleBase:IsSubModuleUnLoading(sub_module_name)
  return self._unloading_map ~= nil and self._unloading_map[sub_module_name] ~= nil
end

function GameMainModuleBase:RegisterSubModuleUnLoadStartDelegate(lua_object, callback, ...)
  return self._unload_start_delegate:Register(lua_object, callback, ...)
end

function GameMainModuleBase:UnRegisterSubModuleUnLoadStartDelegate(bind_id)
  self._unload_start_delegate:UnRegister(bind_id)
end

function GameMainModuleBase:RegisterSubModuleUnLoadPhaseChangedDelegate(lua_object, callback, ...)
  return self._unload_phase_changed_delegate:Register(lua_object, callback, ...)
end

function GameMainModuleBase:UnRegisterSubModuleUnLoadPhaseChangedDelegate(bind_id)
  self._unload_phase_changed_delegate:UnRegister(bind_id)
end

function GameMainModuleBase:RegisterSubModuleUnLoadFinishDelegate(lua_object, callback, ...)
  return self._unload_finish_delegate:Register(lua_object, callback, ...)
end

function GameMainModuleBase:UnRegisterSubModuleUnLoadFinishDelegate(bind_id)
  self._unload_finish_delegate:UnRegister(bind_id)
end

function GameMainModuleBase:SwitchSubModuleGroupActive(ActiveSubModuleGroupList, ClearSubModuleGroupList, SwitchParamTable)
  if self.CurrentSubModuleGroupSwitcher == nil then
    local Switcher = _SP.MakeClass("Module/ModuleBase/GameSubModuleGroupSwitcher").New(self, ActiveSubModuleGroupList, ClearSubModuleGroupList, false, SwitchParamTable)
    Switcher.Delegate_OnSwitchOver:Bind(self, self.OnSubModuleGroupSwitchOver, ActiveSubModuleGroupList, ClearSubModuleGroupList)
    self.CurrentSubModuleGroupSwitcher = Switcher
  else
    _SP.Logger.LogWarn("GameMainModuleBase:SwitchSubModuleGroupActive self.CurrentSubModuleGroupSwitcher ~= nil")
  end
end

function GameMainModuleBase:GetCurrentSwitcherParamTable()
  if self.CurrentSubModuleGroupSwitcher ~= nil then
    return self.CurrentSubModuleGroupSwitcher:GetSwitchParamTable()
  end
  return nil
end

function GameMainModuleBase:OnSubModuleGroupSwitchOver(ActiveSubModuleGroupList, ClearSubModuleGroupList)
  self.CurrentSubModuleGroupSwitcher = nil
  self.OnSwitchModuleGroupOverDelegate:Broadcast(ActiveSubModuleGroupList, ClearSubModuleGroupList)
end

return GameMainModuleBase

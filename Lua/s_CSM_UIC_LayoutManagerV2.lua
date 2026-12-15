local s_CSM_UIC_LayoutManagerV2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local UIControllerSystemType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.UIController
local HorAlignment = _SP.DataManager.DataEnumTypeConfig.WidgetHorAlignment
local VerAlignment = _SP.DataManager.DataEnumTypeConfig.WidgetVerAlignment
local HorAlignmentMap = {
  [HorAlignment.HAlign_Center] = UE.EHorizontalAlignment.HAlign_Center,
  [HorAlignment.HAlign_Fill] = UE.EHorizontalAlignment.HAlign_Fill,
  [HorAlignment.HAlign_Left] = UE.EHorizontalAlignment.HAlign_Left,
  [HorAlignment.HAlign_Right] = UE.EHorizontalAlignment.HAlign_Right
}
local VerAlignmentMap = {
  [VerAlignment.VAlign_Fill] = UE.EVerticalAlignment.VAlign_Fill,
  [VerAlignment.VAlign_Top] = UE.EVerticalAlignment.VAlign_Top,
  [VerAlignment.VAlign_Center] = UE.EVerticalAlignment.VAlign_Center,
  [VerAlignment.VAlign_Bottom] = UE.EVerticalAlignment.VAlign_Bottom
}
local TempSwitchSystemMap = {}
local TempNewSystemList = {}
local TempOldSystemList = {}
local TempNoChangeSystemList = {}
local ResetTable = _SP.SPUtil.ResetTable

function s_CSM_UIC_LayoutManagerV2:OnConstruct()
  self.SwitchHandle = nil
  self.bActive = false
  self.CurSystemGroup = nil
  self.CurSystemTypeMap = {}
  self.CurActiveSystemList = {}
  self.bNeedSwitchInitHUDSystemGroup = false
  self.BaseSystemGroupHandleID = 1
  self.CurDefaultSystemGroup = nil
  self.PendingDefaultSystemGroupInfo = nil
  self.SystemGroupHandleMap = {}
  self.BaseHandleID = 1
  self.HUDWidgetInfo = {}
end

function s_CSM_UIC_LayoutManagerV2:OnInitialize()
  self.MainPanel_BP = self.ViewModel:GetWidgetBlueprintObject("UMG_MainUIController")
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.WorldDataConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldData)
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  self.SystemFuncActiveDispatchMap = {
    [_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ControllerQuit] = self.OnCanActiveControllerQuit
  }
  self:LoadHUDConfigs()
end

function s_CSM_UIC_LayoutManagerV2:LoadHUDConfigs()
  self:InitHUDFunctionConfig()
  self:InitHUDSystemGroupConfig()
  self:InitHUDModuleConfig()
end

function s_CSM_UIC_LayoutManagerV2:ReloadHUDConfigs()
  _SP.DataManager:UnLoadTable(_SP.DataManager.DBConfig.TableType.C_HUDFunction)
  for _, Sheet in pairs(self.HUDSystemGroupCfgMap) do
    _SP.DataManager:UnLoadTable(_SP.DataManager.DBConfig.TableType[Sheet])
  end
  _SP.DataManager:UnLoadTable(_SP.DataManager.DBConfig.TableType.C_HUDSystemGroup)
  _SP.DataManager:UnLoadTable(_SP.DataManager.DBConfig.TableType.C_HUDModuleType)
  self:LoadHUDConfigs()
end

function s_CSM_UIC_LayoutManagerV2:OnUnInitialize()
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
end

function s_CSM_UIC_LayoutManagerV2:InitHUDModuleConfig()
  self.HUDModuleCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HUDModuleType)
end

function s_CSM_UIC_LayoutManagerV2:InitHUDFunctionConfig()
  self.HUDFunctionCfgMap = {}
  local HUDFunctionCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HUDFunction)
  for _, Row in pairs(HUDFunctionCfgTable) do
    self.HUDFunctionCfgMap[Row.FunctionType] = {
      ModuleName = Row.ModuleName,
      WidgetName = Row.WidgetName,
      OverlayName = Row.OverlayName,
      OverlayName_Mobile = Row.OverlayName_Mobile or Row.OverlayName,
      HorAlignment = HorAlignmentMap[Row.HorAlignment],
      VerAlignment = VerAlignmentMap[Row.VerAlignment],
      HorAlignment_Mobile = Row.HorAlignment_Mobile and HorAlignmentMap[Row.HorAlignment_Mobile] or HorAlignmentMap[Row.HorAlignment],
      VerAlignment_Mobile = Row.VerAlignment_Mobile and VerAlignmentMap[Row.VerAlignment_Mobile] or VerAlignmentMap[Row.VerAlignment],
      WorldStateList = Row.WorldStateList,
      bLayoutControl = Row.bLayoutControl or 1
    }
  end
end

function s_CSM_UIC_LayoutManagerV2:InitHUDSystemGroupConfig()
  self.HUDSystemGroupCfgMap = {}
  local HUDSystemGroupCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HUDSystemGroup)
  for _, Row in pairs(HUDSystemGroupCfgTable) do
    local Sheet = Row.Sheet
    self.HUDSystemGroupCfgMap[Row.HUDSystemGroup] = Sheet
  end
  self.GroupHUDCfgMap = {}
  for Group, Sheet in pairs(self.HUDSystemGroupCfgMap) do
    local HUDFunctionStateMap = {}
    self.GroupHUDCfgMap[Group] = HUDFunctionStateMap
    local HUDFunctionCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[Sheet])
    if HUDFunctionCfgTable then
      for _, Row in pairs(HUDFunctionCfgTable) do
        local WorldStateMap = {}
        local Info = {WorldStateMap = WorldStateMap}
        if self.HUDFunctionCfgMap[Row.SystemFunctionType] then
          for Key, Value in pairs(self.HUDFunctionCfgMap[Row.SystemFunctionType]) do
            if nil == Row[Key] then
              Info[Key] = Value
            else
              Info[Key] = Row[Key]
            end
          end
        end
        local WorldStateList = {}
        if Row.WorldStateList and #Row.WorldStateList > 0 then
          WorldStateList = Row.WorldStateList
        elseif self.HUDFunctionCfgMap[Row.SystemFunctionType] and self.HUDFunctionCfgMap[Row.SystemFunctionType].WorldStateList then
          WorldStateList = self.HUDFunctionCfgMap[Row.SystemFunctionType].WorldStateList
        end
        for _, WorldStateStr in pairs(WorldStateList) do
          local WorldState = UE.EWorldState[WorldStateStr]
          if WorldState then
            WorldStateMap[WorldState] = true
          else
            _SP.Logger.LogError("s_CSM_UIC_LayoutManagerV2:InitHUDSystemGroupConfig, WorldState Config is invalid, WorldStateStr: %s, SystemGroup: %s, SystemFunctionType: %d", WorldStateStr, Group, Row.SystemFunctionType)
          end
        end
        HUDFunctionStateMap[Row.SystemFunctionType] = Info
      end
    end
  end
end

function s_CSM_UIC_LayoutManagerV2:OnSubModuleActive()
  self.bNeedSwitchInitHUDSystemGroup = true
end

function s_CSM_UIC_LayoutManagerV2:ResolveDefaultHUDSystemGroup()
  local DefaultHUDSystemGroup = self.ParentSubModule.InitHUDSystemGroup
  if DefaultHUDSystemGroup then
    return DefaultHUDSystemGroup
  end
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local ModuleType = CurrentModule and CurrentModule.ModuleType
  if ModuleType and self.HUDModuleCfgTable then
    for _, Row in pairs(self.HUDModuleCfgTable) do
      if Row.ModuleType == ModuleType and Row.DefaultHUDSystemGroup then
        return Row.DefaultHUDSystemGroup
      end
    end
  end
  return "MainHUD_BigWorld"
end

function s_CSM_UIC_LayoutManagerV2:SwitchInitHUDSystemGroup()
  local PendingInfo = self.PendingDefaultSystemGroupInfo
  local DefaultHUDSystemGroup
  local SwitchReason = _SP.SystemFunctionController.Config.SwitchReason.SystemLogic
  local SystemReason, SystemParams, IsCritical, CustomPriority
  if PendingInfo then
    DefaultHUDSystemGroup = PendingInfo.SystemFunctionGroup
    SwitchReason = PendingInfo.SwitchReason or SwitchReason
    SystemReason = PendingInfo.SystemReason
    SystemParams = PendingInfo.SystemParams
    IsCritical = PendingInfo.IsCritical
    CustomPriority = PendingInfo.CustomPriority
  else
    DefaultHUDSystemGroup = self:ResolveDefaultHUDSystemGroup()
  end
  self.CurDefaultSystemGroup = DefaultHUDSystemGroup
  local SwitcherHandle = _SP.SystemFunctionController:SwitchBackgroundGroup(DefaultHUDSystemGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomPriority)
  if PendingInfo then
    local HandleInfo = PendingInfo.Handle and self.SystemGroupHandleMap[PendingInfo.Handle] or nil
    if HandleInfo then
      HandleInfo.Pending = false
      HandleInfo.SwitcherHandle = SwitcherHandle
      HandleInfo.SystemFunctionGroup = DefaultHUDSystemGroup
    end
    self.PendingDefaultSystemGroupInfo = nil
  end
  self:SwitchHUDGroup(nil, DefaultHUDSystemGroup)
  _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:SwitchInitHUDSystemGroup, Switch to DefaultHUDSystemGroup: %s, fromPendingOverride: %s", tostring(DefaultHUDSystemGroup), tostring(nil ~= PendingInfo))
end

function s_CSM_UIC_LayoutManagerV2:OnLayoutManagerActive(Params)
  self.bActive = true
  self:SwitchHUDGroup(Params)
end

function s_CSM_UIC_LayoutManagerV2:OnLayoutManagerDeActive(Params)
  self.SwitchHandle = nil
end

function s_CSM_UIC_LayoutManagerV2:OnLayoutManagerUpdate(Params, Reason)
  if Reason == _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupUpdateReason.Active then
    self:SwitchHUDGroup(Params)
  end
end

function s_CSM_UIC_LayoutManagerV2:SwitchHUDGroup(Params, PreSystemGroup)
  local SystemTypeList, SystemGroup
  if PreSystemGroup then
    local SystemConfig = _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[PreSystemGroup]
    if not SystemConfig then
      _SP.Logger.LogError("s_CSM_UIC_LayoutManagerV2:SwitchHUDGroup, No SystemFunctionGroup Config, PreSystemGroup: %s", PreSystemGroup)
      return
    end
    SystemGroup = PreSystemGroup
    self.CurSystemGroup = SystemGroup
    SystemTypeList = SystemConfig.SystemTypeList
  else
    self.SwitchHandle = Params.SwitcherHandle
    SystemTypeList = self.SwitchHandle.Context.SystemFunctionGroupConfig.SystemTypeList
    SystemGroup = self.SwitchHandle.Context.SystemFunctionGroup
    self.CurSystemGroup = SystemGroup
  end
  local CurWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  self:DiffSystemTypeList(SystemTypeList, TempNewSystemList, TempOldSystemList, TempNoChangeSystemList)
  for _, SystemType in ipairs(TempNoChangeSystemList) do
    self:CheckShouldChangeSystemNode(SystemType, SystemGroup)
  end
  for _, SystemType in ipairs(TempNewSystemList) do
    self:SetSystemToHUD(SystemGroup, SystemType)
  end
  for _, SystemType in ipairs(TempOldSystemList) do
    self:RemoveSystemFromHUD(SystemGroup, SystemType)
  end
  if not PreSystemGroup then
    self:HandleCurrentActiveSystems(SystemGroup, CurWorldState)
  end
end

function s_CSM_UIC_LayoutManagerV2:DiffSystemTypeList(SystemTypeList, OutNewSystemList, OutOldSystemList, NoChangeSystemList)
  ResetTable(TempSwitchSystemMap)
  ResetTable(OutNewSystemList)
  ResetTable(OutOldSystemList)
  ResetTable(NoChangeSystemList)
  for _, SystemType in ipairs(SystemTypeList) do
    if SystemType ~= UIControllerSystemType then
      TempSwitchSystemMap[SystemType] = true
    end
  end
  for SystemType, _ in pairs(TempSwitchSystemMap) do
    if not self.CurSystemTypeMap[SystemType] then
      table.insert(OutNewSystemList, SystemType)
    else
      table.insert(NoChangeSystemList, SystemType)
    end
  end
  for SystemType, _ in pairs(self.CurSystemTypeMap) do
    if not TempSwitchSystemMap[SystemType] then
      table.insert(OutOldSystemList, SystemType)
    end
  end
end

function s_CSM_UIC_LayoutManagerV2:SetSystemToHUD(SystemGroup, SystemType)
  self:AttachSystemToNode(SystemType, SystemGroup)
end

function s_CSM_UIC_LayoutManagerV2:RemoveSystemFromHUD(SystemGroup, SystemType)
  self.CurSystemTypeMap[SystemType] = nil
end

function s_CSM_UIC_LayoutManagerV2:AttachSystemToNode(SystemType, SystemGroup)
  local HUDCfgMap = self.GroupHUDCfgMap[SystemGroup]
  if not HUDCfgMap then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:AttachSystemToNode, No HUD Group Config in C_HUDSystemGroup, SystemType: %s, SystemGroup: %s", _SP.SystemFunctionController:GetSystemFunctionName(SystemType), SystemGroup)
    return
  end
  local SystemCfg = HUDCfgMap[SystemType]
  if not SystemCfg then
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:AttachSystemToNode, SystemCfg Config not exist in C_HUDFunction, SystemType: %s, SystemGroup: %s", _SP.SystemFunctionController:GetSystemFunctionName(SystemType), SystemGroup)
    return
  end
  local Module = self:GetOtherSubModule(SystemCfg.ModuleName)
  if not Module then
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:AttachSystemToNode, can not find ModuleName %s, SystemType: %s", SystemCfg.ModuleName, _SP.SystemFunctionController:GetSystemFunctionName(SystemType))
    return
  end
  local Widget = Module:GetViewModel():GetWidgetBlueprintObject(SystemCfg.WidgetName)
  if not Widget then
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:AttachSystemToNode, can not find WidgetName %s, SystemType: %s", SystemCfg.WidgetName, _SP.SystemFunctionController:GetSystemFunctionName(SystemType))
    return
  end
  if not Widget:IsValid() then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:AttachSystemToNode, Widget is not valid, WidgetName %s, SystemType: %s", SystemCfg.WidgetName, _SP.SystemFunctionController:GetSystemFunctionName(SystemType))
    return
  end
  local OverlayName = SystemCfg.OverlayName
  local Overlay = self.MainPanel_BP[OverlayName]
  if not Overlay then
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:AttachSystemToNode, can not find OverlayName in UMG_MainUIController, OverlayName: %s, SystemType: %s", OverlayName, _SP.SystemFunctionController:GetSystemFunctionName(SystemType))
    return
  end
  if Overlay:HasChild(Widget) then
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:AttachSystemToNode, already has the Widget, OverlayName: %s, SystemType: %s", OverlayName, _SP.SystemFunctionController:GetSystemFunctionName(SystemType))
    self.CurSystemTypeMap[SystemType] = true
    return
  end
  local OverlaySlot = Overlay:AddChild(Widget)
  if not OverlaySlot then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:AttachSystemToNode, AddChild failed, OverlayName: %s, SystemType: %s, Widget: %s", OverlayName, _SP.SystemFunctionController:GetSystemFunctionName(SystemType), tostring(Widget))
    return
  end
  local HorAlignmentValue, VerAlignmentValue = SystemCfg.HorAlignment, SystemCfg.VerAlignment
  OverlaySlot:SetHorizontalAlignment(HorAlignmentValue)
  OverlaySlot:SetVerticalAlignment(VerAlignmentValue)
  self.CurSystemTypeMap[SystemType] = true
end

function s_CSM_UIC_LayoutManagerV2:CheckShouldChangeSystemNode(SystemType, SystemGroup)
  local HUDCfgMap = self.GroupHUDCfgMap[SystemGroup]
  if not HUDCfgMap then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:CheckShouldChangeSystemNode, No HUD Group Config in C_HUDSystemGroup, SystemType: %s, SystemGroup: %s", _SP.SystemFunctionController:GetSystemFunctionName(SystemType), SystemGroup)
    return
  end
  local SystemCfg = HUDCfgMap[SystemType]
  if not SystemCfg then
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:CheckShouldChangeSystemNode, SystemCfg Config not exist in C_HUDFunction, SystemType: %s, SystemGroup: %s", _SP.SystemFunctionController:GetSystemFunctionName(SystemType), SystemGroup)
    return
  end
  local Module = self:GetOtherSubModule(SystemCfg.ModuleName)
  if not Module then
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:CheckShouldChangeSystemNode, can not find ModuleName %s, SystemType: %s", SystemCfg.ModuleName, _SP.SystemFunctionController:GetSystemFunctionName(SystemType))
    return
  end
  local Widget = Module:GetViewModel():GetWidgetBlueprintObject(SystemCfg.WidgetName)
  if not Widget then
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:CheckShouldChangeSystemNode, can not find WidgetName %s, SystemType: %s", SystemCfg.WidgetName, _SP.SystemFunctionController:GetSystemFunctionName(SystemType))
    return
  end
  if not Widget:IsValid() then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:CheckShouldChangeSystemNode, Widget is not valid, WidgetName %s, SystemType: %s", SystemCfg.WidgetName, _SP.SystemFunctionController:GetSystemFunctionName(SystemType))
    return
  end
  local OverlayName = SystemCfg.OverlayName
  local Overlay = self.MainPanel_BP[OverlayName]
  if not Overlay then
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:CheckShouldChangeSystemNode, can not find OverlayName in UMG_MainUIController, OverlayName: %s, SystemType: %s", OverlayName, _SP.SystemFunctionController:GetSystemFunctionName(SystemType))
    return
  end
  if Overlay:HasChild(Widget) then
    return
  end
  local OverlaySlot = Overlay:AddChild(Widget)
  if not OverlaySlot then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:CheckShouldChangeSystemNode, AddChild failed, OverlayName: %s, SystemType: %s, Widget: %s", OverlayName, _SP.SystemFunctionController:GetSystemFunctionName(SystemType), tostring(Widget))
    return
  end
  local HorAlignmentValue, VerAlignmentValue = SystemCfg.HorAlignment, SystemCfg.VerAlignment
  OverlaySlot:SetHorizontalAlignment(HorAlignmentValue)
  OverlaySlot:SetVerticalAlignment(VerAlignmentValue)
end

function s_CSM_UIC_LayoutManagerV2:RemoveSystemFromNode(SystemType, SystemGroup)
  local HUDCfgMap = self.GroupHUDCfgMap[SystemGroup]
  if not HUDCfgMap then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:RemoveSystemFromNode, No HUD Group Config in C_HUDSystemGroup, SystemType: %s, SystemGroup: %s", _SP.SystemFunctionController:GetSystemFunctionName(SystemType), SystemGroup)
    return
  end
  local SystemCfg = HUDCfgMap[SystemType]
  if not SystemCfg then
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:RemoveSystemFromNode, SystemCfg Config not exist in C_HUDFunction, SystemType: %s, SystemGroup: %s", _SP.SystemFunctionController:GetSystemFunctionName(SystemType), SystemGroup)
    return
  end
  local Module = self:GetOtherSubModule(SystemCfg.ModuleName)
  if not Module then
    return
  end
  local Widget = Module:GetViewModel():GetWidgetBlueprintObject(SystemCfg.WidgetName)
  if not Widget then
    return
  end
  Widget:RemoveFromParent()
end

function s_CSM_UIC_LayoutManagerV2:HandleCurrentActiveSystems(SystemGroup, CurWorldState)
  if not self.SwitchHandle then
    _SP.Logger.LogError("s_CSM_UIC_LayoutManagerV2:HandleCurrentActiveSystems, SwitchHandle is nil")
    return
  end
  local HUDCfgMap = self.GroupHUDCfgMap[SystemGroup]
  if not HUDCfgMap then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:CanSystemActive, No HUD Group Config in C_HUDSystemGroup, SystemGroup: %s", SystemGroup)
    return false
  end
  ResetTable(self.CurActiveSystemList)
  table.insert(self.CurActiveSystemList, UIControllerSystemType)
  for SystemType, _ in pairs(self.CurSystemTypeMap) do
    if self:CanSystemActive(SystemType, SystemGroup, CurWorldState) then
      table.insert(self.CurActiveSystemList, SystemType)
    end
  end
  self.SwitchHandle:SetSystemFunctionActive(self.CurActiveSystemList)
end

function s_CSM_UIC_LayoutManagerV2:CanSystemActive(SystemType, SystemGroup, CurWorldState)
  local HUDCfgMap = self.GroupHUDCfgMap[SystemGroup]
  if not HUDCfgMap then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:CanSystemActive, No HUD Group Config in C_HUDSystemGroup, SystemType: %s, SystemGroup: %s", _SP.SystemFunctionController:GetSystemFunctionName(SystemType), SystemGroup)
    return false
  end
  local SystemCfg = HUDCfgMap[SystemType]
  if not SystemCfg then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:CanSystemActive, No System Config in Group, SystemType: %s, SystemGroup: %s", _SP.SystemFunctionController:GetSystemFunctionName(SystemType), SystemGroup)
    return false
  end
  local Result = 1 == SystemCfg.bLayoutControl and SystemCfg.WorldStateMap[CurWorldState] == true
  if not Result then
    return false
  end
  if not self:CallCanSystemFuncActiveDispatch(SystemType, CurWorldState) then
    return false
  end
  return true
end

function s_CSM_UIC_LayoutManagerV2:OnEnterWorldState(FromStateObj, ToStateObj)
  if not self.bActive then
    return
  end
  if not self.SwitchHandle then
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:OnEnterWorldState, SwitchHandle is nil")
    return
  end
  local ToWorldState = ToStateObj.EWS
  local SystemGroup = self.SwitchHandle.Context.SystemFunctionGroup
  self:HandleCurrentActiveSystems(SystemGroup, ToWorldState)
end

function s_CSM_UIC_LayoutManagerV2:OnCoreTick(DeltaTime)
  if self.bNeedSwitchInitHUDSystemGroup then
    self:SwitchInitHUDSystemGroup()
    self.bNeedSwitchInitHUDSystemGroup = false
  end
end

function s_CSM_UIC_LayoutManagerV2:CallCanSystemFuncActiveDispatch(SystemType, CurWorldState)
  local Func = self.SystemFuncActiveDispatchMap[SystemType]
  if Func then
    return Func(self, CurWorldState)
  end
  return true
end

function s_CSM_UIC_LayoutManagerV2:OnCanActiveControllerQuit(CurWorldState)
  if CurWorldState == UE.EWorldState.EWS_Fight then
    return true
  end
  if not self.WorldRegionModule then
    return true
  end
  if not self.WorldDataConfig then
    return true
  end
  local WorldID = self.WorldRegionModule:GetCurrentWorldID()
  local Row = self.WorldDataConfig[WorldID]
  if not Row then
    return true
  end
  return Row.bDisableQuit ~= true
end

function s_CSM_UIC_LayoutManagerV2:DrawDebugInfo(DeltaTime)
  local Color = UE.FLinearColor(0, 1, 0, 1)
  local SystemFunctionTypeMap = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  local SystemID2Name = {}
  for K, V in pairs(SystemFunctionTypeMap) do
    SystemID2Name[V] = K
  end
  local TextTable = {}
  table.insert(TextTable, "ActiveSystemList:")
  for _, SystemType in ipairs(self.CurActiveSystemList) do
    if SystemID2Name[SystemType] then
      table.insert(TextTable, "    " .. SystemID2Name[SystemType])
    end
  end
  table.insert(TextTable, [[

CurSystemList:]])
  for SystemType, _ in pairs(self.CurSystemTypeMap) do
    if SystemID2Name[SystemType] then
      table.insert(TextTable, "    " .. SystemID2Name[SystemType])
    end
  end
  local SystemTypeListText = table.concat(TextTable, "\n")
  UE.UKismetSystemLibrary.PrintString(_SP.GetWorld(), SystemTypeListText, true, false, Color, 1, "SystemTypeListText")
end

function s_CSM_UIC_LayoutManagerV2:AddWidgetToHUD(WidgetBP, OverlayName, HorAlignment, VerAlignment)
  if not WidgetBP or not OverlayName then
    return
  end
  if type(OverlayName) ~= "string" then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:AddWidgetToHUD, OverlayName is not string")
    return
  end
  local Overlay = self.MainPanel_BP[OverlayName]
  if not Overlay then
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:AddWidgetToHUD, can not find OverlayName in UMG_MainUIController, OverlayName: %s", OverlayName)
    return
  end
  local OverlaySlot = Overlay:AddChild(WidgetBP)
  if not OverlaySlot then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:AddWidgetToHUD, AddChild failed, OverlayName: %s", OverlayName)
    return
  end
  local HorAlignmentValue = HorAlignment or UE.EHorizontalAlignment.HAlign_Left
  local VerAlignmentValue = VerAlignment or UE.EVerticalAlignment.VAlign_Top
  OverlaySlot:SetHorizontalAlignment(HorAlignmentValue)
  OverlaySlot:SetVerticalAlignment(VerAlignmentValue)
  local Handle = self.BaseHandleID
  self.BaseHandleID = self.BaseHandleID + 1
  self.HUDWidgetInfo[Handle] = {WidgetBP = WidgetBP, OverlayName = OverlayName}
  return Handle
end

function s_CSM_UIC_LayoutManagerV2:RemoveWidgetFromHUDByHandle(Handle)
  if not Handle or not self.HUDWidgetInfo[Handle] then
    return
  end
  local WidgetInfo = self.HUDWidgetInfo[Handle]
  local Overlay = self.MainPanel_BP[WidgetInfo.OverlayName]
  if not Overlay then
    return
  end
  Overlay:RemoveChild(WidgetInfo.WidgetBP)
  self.HUDWidgetInfo[Handle] = nil
end

function s_CSM_UIC_LayoutManagerV2:RestoreDefaultHUDSystemGroup(Handle)
  local DefaultGroup = self:ResolveDefaultHUDSystemGroup()
  self.CurDefaultSystemGroup = DefaultGroup
  local SwitcherHandle = _SP.SystemFunctionController:SwitchBackgroundGroup(DefaultGroup, _SP.SystemFunctionController.Config.SwitchReason.SystemLogic)
  if not SwitcherHandle then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:RestoreDefaultHUDSystemGroup switch failed, handle: %s, group: %s", tostring(Handle), DefaultGroup)
  end
end

function s_CSM_UIC_LayoutManagerV2:SetHUDBySystemFunctionGroup(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomPriority)
  if not SystemFunctionGroup or type(SystemFunctionGroup) ~= "string" or "" == SystemFunctionGroup or not _SP.SystemFunctionController:IsGroupValid(SystemFunctionGroup) then
    _SP.Logger.LogError("s_CSM_UIC_LayoutManagerV2:SetHUDBySystemFunctionGroup invalid SystemFunctionGroup: %s", tostring(SystemFunctionGroup))
    return nil
  end
  SwitchReason = SwitchReason or _SP.SystemFunctionController.Config.SwitchReason.SystemLogic
  local ID = self.BaseSystemGroupHandleID
  self.BaseSystemGroupHandleID = self.BaseSystemGroupHandleID + 1
  if not self.CurDefaultSystemGroup then
    local OldPending = self.PendingDefaultSystemGroupInfo
    if OldPending and OldPending.Handle then
      self.SystemGroupHandleMap[OldPending.Handle] = nil
      _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:SetHUDBySystemFunctionGroup pending override replaced, old handle: %s, old group: %s", tostring(OldPending.Handle), tostring(OldPending.SystemFunctionGroup))
    end
    self.PendingDefaultSystemGroupInfo = {
      Handle = ID,
      SystemFunctionGroup = SystemFunctionGroup,
      SwitchReason = SwitchReason,
      SystemReason = SystemReason,
      SystemParams = SystemParams,
      IsCritical = IsCritical,
      CustomPriority = CustomPriority
    }
    self.SystemGroupHandleMap[ID] = {
      Pending = true,
      bDefaultOverride = true,
      SystemFunctionGroup = SystemFunctionGroup
    }
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:SetHUDBySystemFunctionGroup pending override, handle: %s, group: %s, reason: %s", tostring(ID), SystemFunctionGroup, tostring(SwitchReason))
    return ID
  end
  local SwitcherHandle = _SP.SystemFunctionController:SwitchBackgroundGroup(SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, IsCritical, CustomPriority)
  if not SwitcherHandle then
    _SP.Logger.LogWarn("s_CSM_UIC_LayoutManagerV2:SetHUDBySystemFunctionGroup switch failed, group: %s, reason: %s", SystemFunctionGroup, tostring(SwitchReason))
    return nil
  end
  self.SystemGroupHandleMap[ID] = {
    Pending = false,
    bDefaultOverride = false,
    SwitcherHandle = SwitcherHandle,
    SystemFunctionGroup = SystemFunctionGroup
  }
  _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:SetHUDBySystemFunctionGroup switched, handle: %s, group: %s, reason: %s", tostring(ID), SystemFunctionGroup, tostring(SwitchReason))
  return ID
end

function s_CSM_UIC_LayoutManagerV2:DisableHUDSystemFunctionGroup(Handle)
  if not Handle then
    return false
  end
  local HandleInfo = self.SystemGroupHandleMap[Handle]
  if not HandleInfo then
    return false
  end
  self.SystemGroupHandleMap[Handle] = nil
  if HandleInfo.Pending then
    local PendingInfo = self.PendingDefaultSystemGroupInfo
    if PendingInfo and PendingInfo.Handle == Handle then
      self.PendingDefaultSystemGroupInfo = nil
    end
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:DisableHUDSystemFunctionGroup cancel pending override, handle: %s, group: %s", tostring(Handle), tostring(HandleInfo.SystemFunctionGroup))
    return true
  end
  local bReleased = false
  if HandleInfo.SwitcherHandle then
    bReleased = HandleInfo.SwitcherHandle:OnSystemExit() == true
  end
  if HandleInfo.bDefaultOverride then
    self:RestoreDefaultHUDSystemGroup(Handle)
    _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:DisableHUDSystemFunctionGroup release default override, handle: %s, group: %s, released: %s", tostring(Handle), tostring(HandleInfo.SystemFunctionGroup), tostring(bReleased))
    return true
  end
  _SP.Logger.LogFormat("s_CSM_UIC_LayoutManagerV2:DisableHUDSystemFunctionGroup release, handle: %s, group: %s, released: %s", tostring(Handle), tostring(HandleInfo.SystemFunctionGroup), tostring(bReleased))
  return bReleased
end

return s_CSM_UIC_LayoutManagerV2

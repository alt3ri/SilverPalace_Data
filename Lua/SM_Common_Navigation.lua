local SM_Common_Navigation = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Navigation.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Navigation/SMC_Common_Navigation"):New()
SM_Common_Navigation.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Navigation/SL_Common_Navigation"):New()
local X, Y, Z, Dx, Dy, Dz

function SM_Common_Navigation:OnConstruct(MainModuleConfig)
  self.NavPointSetDelegate = {}
  self.NavPointSetNotifyMap = {}
  self.NavPointRemoveNotifyMap = {}
  self.ObjectSystem2PosDelegate = {}
  self.ObjectSystem2HeadDelegate = {}
end

function SM_Common_Navigation:OnInitialize(MainModuleConfig)
end

function SM_Common_Navigation:OnUnInitialize()
  for _, Delegate in pairs(self.ObjectSystem2PosDelegate) do
    Delegate:UnBind()
  end
  for _, Delegate in pairs(self.ObjectSystem2HeadDelegate) do
    Delegate:UnBind()
  end
  for _, Delegate in pairs(self.NavPointSetNotifyMap) do
    Delegate:UnBind()
  end
  for _, Delegate in pairs(self.NavPointRemoveNotifyMap) do
    Delegate:UnBind()
  end
end

function SM_Common_Navigation:NeedAutoTickSystem()
  return true
end

function SM_Common_Navigation:OnSubModuleActive(WaitingList)
  self:OpenWidget("UMG_NavigationMain")
end

function SM_Common_Navigation:GetNavPointInfo(NavType, PointID)
  local NavSys = self.SubSystems.Navigation
  return NavSys:GetNavPointInfo(NavType, PointID)
end

function SM_Common_Navigation:GetNavPointInfoIDListByNavType(NavType)
  local NavSys = self.SubSystems.Navigation
  return NavSys:GetNavPointInfoIDListByNavType(NavType)
end

function SM_Common_Navigation:GetFirstNavPointIDByNavType(NavType)
  local PointIDList = self:GetNavPointInfoIDListByNavType(NavType)
  return PointIDList[1]
end

function SM_Common_Navigation:IsInNavigation(NavType, PointID)
  local NavSys = self.SubSystems.Navigation
  return NavSys:GetNavPointInfo(NavType, PointID) ~= nil
end

function SM_Common_Navigation:GetTrackTagPair()
  local NavSys = self.SubSystems.Navigation
  return NavSys:GetTrackTagPair()
end

function SM_Common_Navigation:GetNavParam()
  local NavSys = self.SubSystems.Navigation
  return NavSys:GetNavParam()
end

function SM_Common_Navigation:SetNavigationPoint(NavType, PointID, NavParam, TrackTagPair)
  local NavSys = self.SubSystems.Navigation
  NavSys:SetNavigationPoint(NavType, PointID, NavParam, TrackTagPair)
end

function SM_Common_Navigation:RemoveNavigationPoint(NavType, PointID)
  local NavSys = self.SubSystems.Navigation
  NavSys:RemoveNavigationPoint(NavType, PointID)
end

function SM_Common_Navigation:EndNavigation(NavType)
  local NavSys = self.SubSystems.Navigation
  NavSys:EndNavigation(NavType)
end

function SM_Common_Navigation:SetNavigationPointByNPCIconInfo(NavType, SystemIndex, NPCID, InstanceID, MapID, Position, NPCInfoCfg, bRetainBefore)
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if not WorldRegionModule then
    local MainModuleName = _SP.FindValueKeyInTbl(_SP.CommonDefine.ModuleType, _SP.ModuleManager.CurrentModuleType)
    _SP.Logger.LogError("SM_Common_Navigation:SetNavigationPointByNPCIconInfo WorldRegionModule is nil, MainModule: %s", tostring(MainModuleName))
    return
  end
  local MapModule = self:GetOtherSubModule("MapSubModule")
  if not MapModule then
    local MainModuleName = _SP.FindValueKeyInTbl(_SP.CommonDefine.ModuleType, _SP.ModuleManager.CurrentModuleType)
    _SP.Logger.LogFormat("SM_Common_Navigation:SetNavigationPointByNPCIconInfo MapSubModule is nil, MainModule: %s", tostring(MainModuleName))
    return
  end
  if not NPCInfoCfg then
    _SP.Logger.LogWarn("SM_Common_Navigation:SetNavigationPointByNPCIconInfo NPCInfoCfg is nil, NPCID: %d", NPCID)
    return
  end
  local IconPath
  if NPCInfoCfg.IconID then
    local IconCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, NPCInfoCfg.IconID)
    IconPath = IconCfg.TopIconPath
    if not IconPath then
      _SP.Logger.LogCfgError("C_MapIconTable", NPCInfoCfg.IconID, "TopIconPath", "SM_Common_Navigation:SetNavigationPointByNPCIconInfo Config error, IconPath not found, NPCID: %d, NPCInfoID: %d, IconID: %s", NPCID, NPCInfoCfg.ID, tostring(NPCInfoCfg.IconID))
      return
    end
  else
    _SP.Logger.LogWarn("SM_Common_Navigation:SetNavigationPointByNPCIconInfo Config error, IconID not found, NPCID: %d, NPCInfoID: %d", NPCID, NPCInfoCfg.ID)
    return
  end
  local WorldID = WorldRegionModule:GetWorldID(MapID)
  if 0 == WorldID then
    _SP.Logger.LogError("SM_Common_Navigation:SetNavigationPointByNPCIconInfo WorldID is 0, MapID: %d", MapID)
    return
  end
  local IconOffset = NPCInfoCfg.NavOffset
  if not IconOffset then
    _SP.Logger.LogError("SM_Common_Navigation:SetNavigationPointByNPCIconInfo Config error, IconOffset not found, NPCIconID: %d", NPCInfoCfg.ID)
    return
  end
  if nil == bRetainBefore or false == bRetainBefore then
    self:EndNavigation(NavType)
  end
  if SystemIndex then
    MapModule:CallSetTagDelegate(SystemIndex, {InstanceID})
  end
  local NavParam = self:GetNavParam()
  NavParam.WorldID = WorldID
  NavParam.LocationX = Position.x + IconOffset.x
  NavParam.LocationY = Position.y + IconOffset.y
  NavParam.LocationZ = Position.z + IconOffset.z
  NavParam.IconPath = IconPath
  NavParam.NavNPCID = NPCID
  local TrackPair = self:GetTrackTagPair()
  TrackPair.TrackType = _SP.DataManager.DataEnumTypeConfig.MapTrackType.NPC
  TrackPair.MapID = WorldID
  TrackPair.TagType = NPCInfoCfg.TagType
  TrackPair.TagID = NPCID
  self:SetNavigationPoint(NavType, NPCID, NavParam, TrackPair)
end

function SM_Common_Navigation:RegisterSetNavPointDelegate(NavObjectType, LuaObject, Callback)
  if not self.NavPointSetDelegate[NavObjectType] then
    self.NavPointSetDelegate[NavObjectType] = _SP.DeclarationUtil.LuaDelegate()
  end
  if self.NavPointSetDelegate[NavObjectType]:IsBinded() then
    _SP.Logger.LogError("SM_Common_Navigation:RegisterSetNavPointDelegate NavObjectType is already registered: %q", NavObjectType)
    return
  end
  self.NavPointSetDelegate[NavObjectType]:Bind(LuaObject, Callback)
end

function SM_Common_Navigation:UnRegisterSetNavPointDelegate(NavObjectType)
  if self.NavPointSetDelegate[NavObjectType] then
    self.NavPointSetDelegate[NavObjectType]:UnBind()
  end
end

function SM_Common_Navigation:CallSetNavPointDelegate(NavObjectType, PointID)
  if self.NavPointSetDelegate[NavObjectType] then
    self.NavPointSetDelegate[NavObjectType]:Execute(NavObjectType, PointID)
    return true
  end
  _SP.Logger.LogFormat("SM_Common_Navigation:CallSetNavPointDelegate NavObjectType is not registered: %q", NavObjectType)
  return false
end

function SM_Common_Navigation:RegisterOnNavPointSetNotifyByNavType(NavType, LuaObject, Callback)
  if not self.NavPointSetNotifyMap[NavType] then
    self.NavPointSetNotifyMap[NavType] = _SP.DeclarationUtil.LuaDelegate()
  end
  if self.NavPointSetNotifyMap[NavType]:IsBinded() then
    _SP.Logger.LogError("SM_Common_Navigation:RegisterOnNavPointSetNotifyByNavType NavType is already registered: %q", NavType)
    return nil
  end
  self.NavPointSetNotifyMap[NavType]:Bind(LuaObject, Callback)
  return true
end

function SM_Common_Navigation:UnRegisterOnNavPointSetNotifyByNavType(NavType)
  if self.NavPointSetNotifyMap[NavType] then
    self.NavPointSetNotifyMap[NavType]:UnBind()
  end
end

function SM_Common_Navigation:CallOnNavPointSetNotifyByNavType(NavType, PointID)
  if self.NavPointSetNotifyMap[NavType] then
    self.NavPointSetNotifyMap[NavType]:Execute(NavType, PointID)
    return true
  end
  return false
end

function SM_Common_Navigation:RegisterOnNavPointRemoveNotifyByNavType(NavType, LuaObject, Callback)
  if not self.NavPointRemoveNotifyMap[NavType] then
    self.NavPointRemoveNotifyMap[NavType] = _SP.DeclarationUtil.LuaDelegate()
  end
  if self.NavPointRemoveNotifyMap[NavType]:IsBinded() then
    _SP.Logger.LogError("SM_Common_Navigation:RegisterOnNavPointRemoveNotifyByNavType NavType is already registered: %q", NavType)
    return nil
  end
  self.NavPointRemoveNotifyMap[NavType]:Bind(LuaObject, Callback)
  return true
end

function SM_Common_Navigation:UnRegisterOnNavPointRemoveNotifyByNavType(NavType)
  if self.NavPointRemoveNotifyMap[NavType] then
    self.NavPointRemoveNotifyMap[NavType]:UnBind()
  end
end

function SM_Common_Navigation:CallOnNavPointRemoveNotifyByNavType(NavType, PointID)
  if self.NavPointRemoveNotifyMap[NavType] then
    self.NavPointRemoveNotifyMap[NavType]:Execute(NavType, PointID)
    return true
  end
  return false
end

function SM_Common_Navigation:RegisterNavPositionHandleDelegate(NavObjectType, LuaObject, Callback)
  if not self.ObjectSystem2PosDelegate[NavObjectType] then
    self.ObjectSystem2PosDelegate[NavObjectType] = _SP.DeclarationUtil.LuaDelegate()
  end
  if self.ObjectSystem2PosDelegate[NavObjectType]:IsBinded() then
    _SP.Logger.LogError("SM_Common_Navigation:RegisterNavPositionHandleDelegate NavObjectType is already registered: %q", NavObjectType)
    return nil
  end
  self.ObjectSystem2PosDelegate[NavObjectType]:Bind(LuaObject, Callback)
  return true
end

function SM_Common_Navigation:UnRegisterNavPositionHandleDelegate(NavObjectType)
  if self.ObjectSystem2PosDelegate[NavObjectType] then
    self.ObjectSystem2PosDelegate[NavObjectType]:UnBind()
  end
end

function SM_Common_Navigation:CallNavPositionHandle(NavObjectType, InstanceID, Position, TempStateParams)
  if nil == NavObjectType then
    _SP.Logger.LogWarn("SM_Common_Navigation:RegisterNavHeadHandleDelegate NavObjectType is nil,InstanceID is %d,Position is %s", InstanceID, Position)
    return false
  end
  if self.ObjectSystem2PosDelegate[NavObjectType] then
    self.ObjectSystem2PosDelegate[NavObjectType]:Execute(InstanceID, Position, TempStateParams)
    return true
  end
  _SP.Logger.LogWarn("SM_Common_Navigation:CallNavPositionHandle NavObjectType is not registered: %q", NavObjectType)
  return false
end

function SM_Common_Navigation:RegisterNavHeadHandleDelegate(NavObjectType, LuaObject, Callback)
  if not self.ObjectSystem2HeadDelegate[NavObjectType] then
    self.ObjectSystem2HeadDelegate[NavObjectType] = _SP.DeclarationUtil.LuaDelegate()
  end
  if self.ObjectSystem2HeadDelegate[NavObjectType]:IsBinded() then
    _SP.Logger.LogError("SM_Common_Navigation:RegisterNavHeadHandleDelegate NavObjectType is already registered: %q", NavObjectType)
    return nil
  end
  self.ObjectSystem2HeadDelegate[NavObjectType]:Bind(LuaObject, Callback)
  return true
end

function SM_Common_Navigation:UnRegisterNavHeadHandleDelegate(NavObjectType)
  if self.ObjectSystem2HeadDelegate[NavObjectType] then
    self.ObjectSystem2HeadDelegate[NavObjectType]:UnBind()
  end
end

function SM_Common_Navigation:CallNavHeadHandle(ObjectSystemType, InstanceID, bHide)
  if nil == ObjectSystemType then
    _SP.Logger.LogWarn("SM_Common_Navigation:RegisterNavHeadHandleDelegate ObjectSystemType is nil,InstanceID is %d,bHide is %b", InstanceID, bHide)
    return false
  end
  if self.ObjectSystem2HeadDelegate[ObjectSystemType] then
    self.ObjectSystem2HeadDelegate[ObjectSystemType]:Execute(InstanceID, bHide)
    return true
  end
  return false
end

function SM_Common_Navigation:GetTargetDistanceSquareToPlayer(TargetX, TargetY, TargetZ)
  local RoleModule = self:GetOtherSubModule("RoleManager")
  if not RoleModule then
    return 0
  end
  X, Y, Z = RoleModule:GetCharacterLocation()
  Dx = TargetX - X
  Dy = TargetY - Y
  Dz = TargetZ - Z
  return math.floor(Dx * Dx + Dy * Dy + Dz * Dz)
end

function SM_Common_Navigation:GetTargetXYDistanceSquareToPlayer(TargetX, TargetY)
  local RoleModule = self:GetOtherSubModule("RoleManager")
  if not RoleModule then
    return 0
  end
  X, Y, Z = RoleModule:GetCharacterLocation()
  Dx = TargetX - X
  Dy = TargetY - Y
  return math.floor(Dx * Dx + Dy * Dy)
end

return SM_Common_Navigation

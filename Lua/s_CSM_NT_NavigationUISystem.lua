local s_CSM_NT_NavigationUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ResetTable = _SP.SPUtil.ResetTable
local SPUILib = UE.USPUIFunctionLibrary

local function ResetTableRecursive(InTable)
  if type(InTable) ~= "table" then
    return
  end
  if not InTable then
    return {}
  end
  for k, v in pairs(InTable) do
    if type(v) == "table" then
      ResetTableRecursive(v)
    else
      InTable[k] = nil
    end
  end
end

local function ResetTable2D(InTable)
  for k, row in pairs(InTable) do
    for kk, _ in pairs(row) do
      InTable[k][kk] = nil
    end
  end
end

function s_CSM_NT_NavigationUISystem:OnConstruct()
  self.DisplayWidgets = {}
  self.PointWidgetTable = {}
  self.RefreshList = _SP.DeclarationUtil.LuaDoublyLinkedList()
  self.WaitRemoveList = _SP.DeclarationUtil.LuaDoublyLinkedList()
  self.BattleTickCount = 3
  self.NormalTickCount = 1
  self.RefreshCountPerFrame = self.NormalTickCount
  self.CreateWidgetMaxNum = 1
  self.RemoveCntPerFrame = 1
  self.ThisFrameCreateWidgetNum = 0
  self.ThisFrameRemoveWidgetNum = 0
  self.NavigationTrackManager = self:GetSubModuleOtherSystem("NavigationTrackManager")
  if not self.NavigationTrackManager then
    _SP.Logger.LogError("s_CSM_NT_NavigationUISystem:OnConstruct --- NavigationTrackManager is nil")
  end
  self:InitTempMembers()
end

function s_CSM_NT_NavigationUISystem:InitTempMembers()
  self.CurrentNavPointList = {}
  self.TempUpdatePointWidgetList = {}
  self.TempRemovePointList = {}
  self.TempRecycleWidgetTable = {}
  self.NavDataWrapPool = _SP.BaseType.SimpleObjectPool:new({})
end

function s_CSM_NT_NavigationUISystem:RegisterTick(luaObject)
  if not luaObject then
    _SP.Logger.LogError("s_CSM_NT_NavigationUISystem:Register --- luaObject nil")
    return nil
  end
  luaObject.accumDeltaTime = 0.0
  self.RefreshList:add(luaObject, 0)
  return luaObject
end

function s_CSM_NT_NavigationUISystem:UnRegisterTick(BindID)
  if not BindID or not self.RefreshList then
    return
  end
  self.RefreshList:remove(BindID)
end

function s_CSM_NT_NavigationUISystem:OnInitialize(waitingList)
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  self.OnWorldStateEnterHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
  self.RefreshCountPerFrame = _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight and self.BattleTickCount or self.NormalTickCount
end

function s_CSM_NT_NavigationUISystem:OnUnInitialize()
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
  if self.OnWorldStateEnterHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateEnterHandle)
    self.OnWorldStateEnterHandle = nil
  end
  if self.RefreshList then
    while self.RefreshList:count() > 0 do
      self.RefreshList:pop()
    end
    self.RefreshList = nil
  end
  self:ClearAllNavigationWidgets()
end

function s_CSM_NT_NavigationUISystem:OnWorldStateEnter(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Fight then
    self.RefreshCountPerFrame = self.BattleTickCount
  elseif FromWorldState.EWS == UE.EWorldState.EWS_Fight then
    self.RefreshCountPerFrame = self.NormalTickCount
  end
end

function s_CSM_NT_NavigationUISystem:OnActive(WaitingList)
end

function s_CSM_NT_NavigationUISystem:GetUITypeByNavType(NavType)
  local NavSMC = self.NavSys.SubModuleConfig
  local UIType = NavSMC.NavUIDefaultType
  if self.NavSys then
    local NavTypeInfo = self.NavSys:GetNavTypeConfigByNavType(NavType)
    if NavTypeInfo and NavTypeInfo.UIType then
      UIType = NavTypeInfo.UIType
    end
    return UIType
  else
    return UIType
  end
end

function s_CSM_NT_NavigationUISystem:PlayPointsAnim(NavType)
  if self.NavSys then
    local NavSMC = self.NavSys.SubModuleConfig
    local DefaultDisplayWidgets = self.DisplayWidgets[NavSMC.NavUIDefaultType]
    if DefaultDisplayWidgets then
      local CurViewModel = self.ParentSubModule:GetViewModel()
      if CurViewModel then
        for NavUniqueID, NavWidgetHandleID in pairs(DefaultDisplayWidgets) do
          local bShouldPlayAnim = true
          if NavType then
            local PointWidgetData = self.PointWidgetTable[NavUniqueID]
            if not (PointWidgetData and PointWidgetData.PointInfo) or PointWidgetData.PointInfo.NavType ~= NavType then
              bShouldPlayAnim = false
            end
          end
          if bShouldPlayAnim then
            local WidgetController = CurViewModel:GetWidgetLuaObjectByID(NavWidgetHandleID)
            if WidgetController then
              if WidgetController.WidgetBP.Navigation_In then
                WidgetController:PlayAnimation("Navigation_In")
              elseif WidgetController.WidgetBP.Common_In then
                WidgetController:PlayAnimation("Common_In")
              end
            end
          end
        end
      end
    end
  end
end

function s_CSM_NT_NavigationUISystem:RequestCreateNavigationTrack(StyleTypeID, TrackPosX, TrackPosY, TrackPosZ, NavType, PointID, FunctionConsumerType, ConsumerID, SocketName, OffsetLocationX, OffsetLocationY, OffsetLocationZ)
  if self.NavigationTrackManager then
    return self.NavigationTrackManager:RequestCreateNavigationTrack(StyleTypeID, TrackPosX, TrackPosY, TrackPosZ, NavType, PointID, FunctionConsumerType, ConsumerID, SocketName, OffsetLocationX, OffsetLocationY, OffsetLocationZ)
  else
    _SP.Logger.LogError("s_CSM_NT_NavigationUISystem:RequestCreateNavigationTrack --- NavigationTrackManager is nil")
  end
end

function s_CSM_NT_NavigationUISystem:RequestDestroyNavigationTrack(ControllerID)
  if self.NavigationTrackManager then
    self.NavigationTrackManager:RequestDestroyNavigationTrack(ControllerID)
  else
    _SP.Logger.LogError("s_CSM_NT_NavigationUISystem:RequestDestroyNavigationTrack --- NavigationTrackManager is nil")
  end
end

function s_CSM_NT_NavigationUISystem:OnFastCoreTick(DeltaTime)
  if not self.NavSys then
    self.NavSys = _SP.ModuleManager.CurrentModule.SubModules.NavigationSubModule.SubSystems.Navigation
    return
  end
  ResetTable(self.CurrentNavPointList)
  local bNeedRefresh = self.NavSys:RefreshNavPointsCurrentWorld(DeltaTime, self.CurrentNavPointList)
  if not bNeedRefresh then
    return
  end
  ResetTable(self.TempUpdatePointWidgetList)
  for i = 1, #self.CurrentNavPointList do
    local PointInfo = self.CurrentNavPointList[i]
    local PointWidgetData = self.PointWidgetTable[PointInfo.NavUniqueID]
    if PointWidgetData then
      PointWidgetData.PointInfo = PointInfo
      self.TempUpdatePointWidgetList[#self.TempUpdatePointWidgetList + 1] = PointWidgetData
    else
      local WrapData = self.NavDataWrapPool:PopObject()
      WrapData.PointInfo = PointInfo
      WrapData.WidgetController = nil
      WrapData.IsValid = true
      self.TempUpdatePointWidgetList[#self.TempUpdatePointWidgetList + 1] = WrapData
    end
  end
  self.ThisFrameCreateWidgetNum = 0
  self.ThisFrameRemoveWidgetNum = 0
  for _, v in ipairs(self.TempUpdatePointWidgetList) do
    local WidgetController
    v.IsValid = true
    if not v.WidgetController then
      if not v.NavWidgetHandleID and self.ThisFrameCreateWidgetNum < self.CreateWidgetMaxNum then
        local PointInfo = v.PointInfo
        local NavType = PointInfo.NavType
        local NavUniqueID = PointInfo.NavUniqueID
        local UIType = self:GetUITypeByNavType(NavType)
        local WidgetIDTable = self:RequestCreateNavigationTrack(UIType, PointInfo.UIWorldLocation.X, PointInfo.UIWorldLocation.Y, PointInfo.UIWorldLocation.Z, NavType, PointInfo.PointID, PointInfo.FunctionConsumerType, PointInfo.ConsumerID, PointInfo.SocketName, PointInfo.OffsetLocationX, PointInfo.OffsetLocationY, PointInfo.OffsetLocationZ)
        if WidgetIDTable and WidgetIDTable[1] then
          self.ThisFrameCreateWidgetNum = self.ThisFrameCreateWidgetNum + 1
          v.NavWidgetHandleID = WidgetIDTable[1]
          v.PointInfo.NavWidgetHandleID = WidgetIDTable[1]
          if nil == self.DisplayWidgets[UIType] then
            self.DisplayWidgets[UIType] = {}
          end
          self.DisplayWidgets[UIType][NavUniqueID] = WidgetIDTable[1]
          self.PointWidgetTable[NavUniqueID] = v
        end
      elseif self.NavigationTrackManager.TrackControllerIDToTrackIDMap[v.NavWidgetHandleID] then
        local CurViewModel = self.ParentSubModule:GetViewModel()
        if CurViewModel then
          WidgetController = CurViewModel:GetWidgetLuaObjectByID(v.NavWidgetHandleID)
          if WidgetController then
            v.WidgetController = WidgetController
          end
        end
      end
    end
  end
  ResetTable(self.TempRemovePointList)
  for UniqueID, v in pairs(self.PointWidgetTable) do
    if not v.IsValid then
      self.WaitRemoveList:add(UniqueID, v)
    else
      v.IsValid = false
      self.WaitRemoveList:remove(UniqueID)
    end
  end
  if 0 == self.ThisFrameCreateWidgetNum then
    self:HandleRemoveList()
  end
  for key, value in pairs(self.RefreshList) do
    key.accumDeltaTime = (key.accumDeltaTime or 0) + DeltaTime
  end
  if 0 == self.ThisFrameRemoveWidgetNum and 0 == self.ThisFrameCreateWidgetNum then
    self:DispatchRefreshByQueue()
  end
end

function s_CSM_NT_NavigationUISystem:HandleRemoveList()
  if 0 == self.WaitRemoveList:count() then
    return
  end
  for i = 1, self.RemoveCntPerFrame do
    local UniqueID, PointWidgetData = self.WaitRemoveList:pop()
    if not (UniqueID and PointWidgetData) then
      break
    end
    local NavType = PointWidgetData.PointInfo.NavType
    local UIType = self:GetUITypeByNavType(NavType)
    local NavWidgetHandleID = PointWidgetData.NavWidgetHandleID
    if NavWidgetHandleID then
      local CurViewModel = self.ParentSubModule:GetViewModel()
      local WidgetController = CurViewModel and CurViewModel:GetWidgetLuaObjectByID(NavWidgetHandleID) or nil
      if WidgetController then
        WidgetController:UnRegisterTick()
      end
      self:RequestDestroyNavigationTrack(NavWidgetHandleID)
    end
    if self.DisplayWidgets[UIType] and self.DisplayWidgets[UIType][UniqueID] then
      self.DisplayWidgets[UIType][UniqueID] = nil
    end
    self.PointWidgetTable[UniqueID] = nil
    PointWidgetData.PointInfo = nil
    self.NavDataWrapPool:PushObject(PointWidgetData)
    self.ThisFrameRemoveWidgetNum = self.ThisFrameRemoveWidgetNum + 1
  end
end

function s_CSM_NT_NavigationUISystem:DispatchRefreshByQueue()
  if 0 == self.RefreshList:count() then
    return
  end
  for i = 1, self.RefreshCountPerFrame do
    local key, value = self.RefreshList:pop()
    if not (key and value) then
      break
    end
    key:OnTick_Base(key.accumDeltaTime)
    key.accumDeltaTime = 0
    if nil ~= key then
      self.RefreshList:add(key, value)
    end
  end
end

function s_CSM_NT_NavigationUISystem:ClearAllNavigationWidgets()
  for i = 1, #self.CurrentNavPointList do
    local PointInfo = self.CurrentNavPointList[i]
    local NavUniqueID = PointInfo.NavUniqueID
    local PointWidgetData = self.PointWidgetTable[NavUniqueID]
    if PointWidgetData and PointWidgetData.WidgetController and PointWidgetData.NavWidgetHandleID then
      self:RequestDestroyNavigationTrack(PointWidgetData.NavWidgetHandleID)
    end
  end
end

return s_CSM_NT_NavigationUISystem

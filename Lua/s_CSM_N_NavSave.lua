local s_CSM_N_NavSave = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local CheckSaveInterval = 1
local NavPoolTypeParam = {_type = "map"}

function s_CSM_N_NavSave:OnConstruct()
  self.bNeedSave = false
  self.bRecoveringPoint = false
  self.SavePointCache = {}
  self.RemoveSavePointCache = {}
  self.AccTime = 0
  self:InitNavInfoSaveMap()
end

function s_CSM_N_NavSave:InitNavInfoSaveMap()
  self.NavInfoSaveMap = {version = 1}
  self.NavSaveTypePool = _SP.BaseType.SimpleObjectPool:new(NavPoolTypeParam)
  self.NavSaveTypePool:Prepare(4)
end

function s_CSM_N_NavSave:OnInitialize(WaitingList)
  self.NavSys = self.ParentSubModule.SubSystems.Navigation
  self.WaitHandle = WaitingList:RegisterWaitingList("NavSaveInit")
end

function s_CSM_N_NavSave:OnUnInitialize()
end

function s_CSM_N_NavSave:OnClear(WaitingList)
  self:HandleSaveNavPoint()
end

function s_CSM_N_NavSave:IsRecoveringPoint()
  return self.bRecoveringPoint
end

function s_CSM_N_NavSave:SetSavePoint(NavType, NavPointInfo)
  if not (self.bNeedSave and NavPointInfo) or not NavPointInfo.PointID then
    return
  end
  local pointID = NavPointInfo.PointID
  self:SetNavSaveInfoMap(NavType, pointID)
end

function s_CSM_N_NavSave:SetRemoveSavePoint(NavType, PointID)
  if not (self.bNeedSave and NavType) or not PointID then
    return
  end
  self:RemoveNavSaveInfoMap(NavType, PointID)
end

function s_CSM_N_NavSave:OnCoreTick(DeltaTime)
  if self.WaitHandle then
    self.WaitHandle:OnWaitingOver()
    self.WaitHandle = nil
    self.bNeedSave = false
    self.bRecoveringPoint = true
    self:HandleRecoverNavPoint()
    self.bNeedSave = true
    self.bRecoveringPoint = false
    return
  end
  if self.bNewSaveNav then
    self.bNewSaveNav = false
    _SP.GameSettingSystem:SaveCustomCommonSetting()
    return
  end
  self.AccTime = self.AccTime + DeltaTime
  if self.AccTime < CheckSaveInterval then
    return
  end
  self.AccTime = 0
  self:HandleSaveNavPoint()
end

function s_CSM_N_NavSave:HandleSaveNavPoint()
  if self.bChangeSaveInfo then
    _SP.GameSettingSystem:SetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User, _SP.DataManager.DataEnumTypeConfig.ECustomSettingID.Nav_Save, self.NavInfoSaveMap)
    self.bChangeSaveInfo = false
    self.bNewSaveNav = true
  end
end

function s_CSM_N_NavSave:HandleRecoverNavPoint()
  local CurNavInfoSaveMap = _SP.GameSettingSystem:GetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingID.Nav_Save)
  if not CurNavInfoSaveMap or type(CurNavInfoSaveMap) ~= "table" then
    return
  end
  for NavType, NavInfo in pairs(CurNavInfoSaveMap) do
    local NumNavType = tonumber(NavType)
    if type(NavInfo) == "table" then
      for CurPointId, _Info in pairs(NavInfo) do
        local PointID = tonumber(CurPointId)
        if nil ~= PointID then
          self:SetNavSaveInfoMap(NumNavType, PointID)
          local NavTypeInfo = self.NavSys:GetNavTypeConfigByNavType(NumNavType)
          if NavTypeInfo then
            self.ParentSubModule:CallSetNavPointDelegate(NavTypeInfo.NavObjectType, PointID)
          end
        end
      end
    end
  end
end

function s_CSM_N_NavSave:InitNavInfoMap(NavType)
  if not self.NavInfoSaveMap.value then
    self.NavInfoSaveMap.value = self.NavSaveTypePool:PopObject()
  end
  if not self.NavInfoSaveMap.value[NavType] then
    self.NavInfoSaveMap.value[NavType] = self.NavSaveTypePool:PopObject()
  end
end

function s_CSM_N_NavSave:SetNavSaveInfoMap(NavType, PointID)
  self:InitNavInfoMap(NavType)
  if self.NavInfoSaveMap.value[NavType][PointID] ~= true then
    self.NavInfoSaveMap.value[NavType][PointID] = true
    self.bChangeSaveInfo = true
  end
end

function s_CSM_N_NavSave:RemoveNavSaveInfoMap(NavType, PointID)
  if not (self.NavInfoSaveMap and self.NavInfoSaveMap.value) or not self.NavInfoSaveMap.value[NavType] then
    return
  end
  if self.NavInfoSaveMap.value[NavType][PointID] ~= nil then
    self.NavInfoSaveMap.value[NavType][PointID] = nil
    self.bChangeSaveInfo = true
  end
end

return s_CSM_N_NavSave

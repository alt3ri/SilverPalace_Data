local s_CSM_H_HomesteadDecoration = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_H_HomesteadDecoration:OnConstruct(waitingList)
end

function s_CSM_H_HomesteadDecoration:OnInitialize(waitingList)
  local world_region_module = self:GetOtherSubModule("WorldRegionModule")
  if nil == world_region_module then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadDecoration:OnInitialize WorldRegionModule nil")
    return
  end
  local HomeDecorationModule = self.ParentSubModule:GetOtherSubModule("HomeDecoration")
  if nil == HomeDecorationModule then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadDecoration:OnInitialize HomeDecorationModule nil")
    return
  end
  local InteriorHouseID = self.ParentSubModule:GetCurrentInteriorHouseID()
  local map_id = tonumber(world_region_module:GetCurrentMapID())
  if not InteriorHouseID or not map_id then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadDecoration:OnInitialize Invalid InteriorHouseID or map_id")
    return
  end
  local HomeDecorationData, ErrorMessage = self.ParentSubModule:GetHomeDecorationInitializeData(InteriorHouseID, map_id)
  if nil == HomeDecorationData then
    _SP.Logger.LogWarn(string.format("s_CSM_H_HomesteadDecoration:OnInitialize furniture data not ready, house_id=%s, map_id=%s, reason=%s", tostring(InteriorHouseID), tostring(map_id), tostring(ErrorMessage)))
    return
  end
  HomeDecorationModule:InitializeMap(HomeDecorationData)
end

function s_CSM_H_HomesteadDecoration:OnUnInitialize()
end

function s_CSM_H_HomesteadDecoration:OnClear(waitingList)
end

function s_CSM_H_HomesteadDecoration:OnActive()
end

return s_CSM_H_HomesteadDecoration

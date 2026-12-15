local It_Abyss_DataStore = {}

function It_Abyss_DataStore:OnConstruct(AbyssSystem)
  self.AbyssInfo = {}
  self.AbyssSystem = AbyssSystem
end

function It_Abyss_DataStore:InitAbyssInfoList(active_abyss_list)
  self.AbyssInfo = {}
  for _, v in pairs(active_abyss_list or {}) do
    local TempAbyssInfo = {
      ID = v.abyss_id,
      LayerList = {},
      StarTotal = 0,
      StarRewarded = 0,
      StartTime = v.start_time or 0,
      EndTime = v.end_time or 0
    }
    self.AbyssInfo[v.abyss_id] = TempAbyssInfo
  end
  if not next(self.AbyssInfo) then
    return
  end
  local AbyssLayerTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable)
  for _, v in pairs(AbyssLayerTable or {}) do
    if self.AbyssInfo[v.AbyssID] then
      local TempAbyssLayerInfo = {
        LayerIndex = v.LayerIndex,
        Star = 0,
        bPassed = false
      }
      self.AbyssInfo[v.AbyssID].LayerList[v.LayerIndex] = TempAbyssLayerInfo
    end
  end
end

function It_Abyss_DataStore:SetAbyssSnapShot(AbyssID, LayerIndex, RoomIndex)
  if AbyssID and LayerIndex and RoomIndex and AbyssID > 0 and LayerIndex > 0 and RoomIndex > 0 then
    self.AbyssSnapShot = {
      AbyssID = AbyssID,
      LayerIndex = LayerIndex,
      RoomIndex = RoomIndex
    }
    _SP.Logger.LogFormat("s_CSM_AS_AbyssMain:It_Abyss_DataStore:SetAbyssSnapShot, Abyss SnapShot Info AbyssID:%q, LayerIndex:%q, RoomIndex:%q", self.AbyssSnapShot.AbyssID, self.AbyssSnapShot.LayerIndex, self.AbyssSnapShot.RoomIndex)
  else
    self.AbyssSnapShot = nil
    _SP.Logger.Log("s_CSM_AS_AbyssMain:It_Abyss_DataStore:SetAbyssSnapShot, No Abyss SnapShot Info")
  end
end

function It_Abyss_DataStore:UpdateServerAbyssData(abyss_list)
  if abyss_list then
    for _, v in pairs(abyss_list) do
      if self.AbyssInfo[v.abyss_id] then
        self.AbyssInfo[v.abyss_id].StarTotal = v.star_total
        self.AbyssInfo[v.abyss_id].StarRewarded = v.star_awarded
        for _, Layer in pairs(v.layer_list or {}) do
          local TempLayerData = {
            LayerIndex = Layer.layer,
            Star = Layer.star,
            bPassed = Layer.is_passed
          }
          self.AbyssInfo[v.abyss_id].LayerList[TempLayerData.LayerIndex] = TempLayerData
        end
      else
        _SP.Logger.LogFormat("s_CSM_AS_AbyssMain:It_Abyss_DataStore:UpdateServerAbyssData AbyssID:%q dont show, skip.", v.abyss_id)
      end
    end
  else
    _SP.Logger.Log("s_CSM_AS_AbyssMain:It_Abyss_DataStore:UpdateServerAbyssData abyss_list is nil")
  end
end

function It_Abyss_DataStore:GetAbyssData(AbyssID)
  return self.AbyssInfo[AbyssID]
end

function It_Abyss_DataStore:GetAbyssSnapShot()
  return self.AbyssSnapShot
end

return It_Abyss_DataStore

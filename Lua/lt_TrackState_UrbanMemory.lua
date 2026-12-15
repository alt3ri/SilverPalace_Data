local lt_TrackState_UrbanMemory = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/TrackState/lt_TrackState_Base")

function lt_TrackState_UrbanMemory:InitState()
  self.UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
  if not self.UrbanMemoryModule then
    _SP.Logger.LogError("UrbanMemory is nil")
    return
  end
  self.BindID = self.UrbanMemoryModule:Register_Delegate_ObserveCollection_State(self, self.OnStateChange)
  self:OnStateChange()
end

function lt_TrackState_UrbanMemory:OnDestroy()
  if self.UrbanMemoryModule then
    self.UrbanMemoryModule:UnRegister_Delegate_ObserveCollection_State(self.BindID)
  end
end

function lt_TrackState_UrbanMemory:OnStateChange(observe_cfg_id)
  local NPCID = self.Controller.PointID
  local NPCCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, NPCID)
  if not NPCCfg then
    _SP.Logger.LogCfgError("P_FunctionalNPCTable", NPCID, nil, "lt_TrackState_UrbanMemory:InitStateChange Config error, NPCID: %d", NPCID)
    return
  end
  local observe_state = self.UrbanMemoryModule:GetObserveCollectionStateByID(NPCCfg.TemplateID)
  local UrbanMemorySys = self.UrbanMemoryModule:GetSubModuleSystem("UrbanMemory")
  if not UrbanMemorySys then
    _SP.Logger.LogError("UrbanMemorySys is nil")
    return
  end
  local IconState = UrbanMemorySys:GetIconState(observe_state, NPCCfg.TemplateID)
  if IconState == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Complete then
    _SP.Logger.LogWarn("lt_TrackState_UrbanMemory:InitStateChange IconState is Complete,ObserveID:" .. NPCCfg.TemplateID)
    IconState = _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Reach
  end
  local ObserveCollection = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ObserveCollectionParamTable, IconState)
  local MapIconID = ObserveCollection.IconPathID
  local IconCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, MapIconID)
  local IconPath = IconCfg.TopIconPath
  self:LoadImage(self.WidgetBP.NavPoint, IconPath)
end

return lt_TrackState_UrbanMemory

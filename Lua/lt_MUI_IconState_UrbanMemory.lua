local lt_MUI_IconState_UrbanMemory = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Base")

function lt_MUI_IconState_UrbanMemory:InitState()
  self.UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
  if not self.UrbanMemoryModule then
    _SP.Logger.LogError("UrbanMemory is nil")
    return
  end
  self.UrbanMemorySys = self.UrbanMemoryModule:GetSubModuleSystem("UrbanMemory")
  if not self.UrbanMemorySys then
    _SP.Logger.LogError("UrbanMemorySys is nil")
    return
  end
  self.BindID = self.UrbanMemoryModule:Register_Delegate_ObserveCollection_State(self, self.OnStateChange)
  self:InitStateChange()
end

function lt_MUI_IconState_UrbanMemory:OnDestroy()
  if self.UrbanMemoryModule then
    self.UrbanMemoryModule:UnRegister_Delegate_ObserveCollection_State(self.BindID)
  end
end

function lt_MUI_IconState_UrbanMemory:InitStateChange()
  local NPCID = self.IconObject.TagInfoWrap.TagInfo.TagID
  local NPCCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, NPCID)
  if not NPCCfg then
    _SP.Logger.LogCfgError("P_FunctionalNPCTable", NPCID, nil, "lt_MUI_IconState_UrbanMemory:InitStateChange Config error, NPCID: %d", NPCID)
    return
  end
  local observe_state = self.UrbanMemoryModule:GetObserveCollectionStateByID(NPCCfg.TemplateID)
  local IconState = self.UrbanMemorySys:GetIconState(observe_state, NPCCfg.TemplateID)
  if IconState == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Complete then
    _SP.Logger.LogWarn("lt_MUI_IconState_UrbanMemory:InitStateChange IconState is Complete,ObserveID:" .. NPCCfg.TemplateID)
    return
  end
  local ObserveCollection = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ObserveCollectionParamTable, IconState)
  local MapIconID = ObserveCollection.IconPathID
  self:SetAndLoadIcon(self.Widget.MiniMap_Icon, MapIconID)
end

function lt_MUI_IconState_UrbanMemory:OnStateChange(observe_cfg_id)
  local NPCID = self.IconObject.TagInfoWrap.TagInfo.TagID
  local NPCCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, NPCID)
  if not NPCCfg then
    _SP.Logger.LogCfgError("P_FunctionalNPCTable", NPCID, nil, "lt_MUI_IconState_UrbanMemory:OnStateChange Config error, NPCID: %d", NPCID)
    return
  end
  local ObserveID = NPCCfg.TemplateID
  if ObserveID ~= observe_cfg_id then
    return
  end
  local observe_state = self.UrbanMemoryModule:GetObserveCollectionStateByID(ObserveID)
  local IconState = self.UrbanMemorySys:GetIconState(observe_state, ObserveID)
  if IconState == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Complete then
    _SP.Logger.LogWarn("lt_MUI_IconState_UrbanMemory:OnStateChange IconState is Complete,ObserveID:" .. ObserveID)
    return
  end
  local ObserveCollection = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ObserveCollectionParamTable, IconState)
  local MapIconID = ObserveCollection.IconPathID
  self:SetAndLoadIcon(self.Widget.MiniMap_Icon, MapIconID)
end

return lt_MUI_IconState_UrbanMemory

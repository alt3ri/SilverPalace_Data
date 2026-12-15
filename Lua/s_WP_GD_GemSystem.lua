local s_WP_GD_GemSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local GemModeType = {
  Normal = 1,
  Evolution = 2,
  Synthesis = 3
}

function s_WP_GD_GemSystem:OnConstruct()
  self._gem_data_map = {}
  self._gem_sorted_list = {}
  self._synthesis_gem_map = {}
  self._evolution_gem_map = {}
  self._gem_table = {}
  self._gem_param_table = {}
  self.CurMergeList = {}
  self.CurEvolveList = {}
  self.AwardGemData = {}
  self.Delegate_GemSelectData = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_GemEvolutionData = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_GemMergeData = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_GemRandomData = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_GemAutoEquipOff = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_GemSelectData_Result = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_GemEvolve_Result = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_GemMerge_Result = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_GemBagDataUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._gem_data_ready = false
  self.CompendiumDataReadyBindID = nil
  self.CompendiumEntryChangedBindID = nil
  if self:IsInWantedPosterModule() then
    self.IsDisconnected = false
    local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
    self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.onDisConnected)
    self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.onEstablished)
    self.Handler_GemsRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_GEMS_RSP.cmd, self, self.recv_WP_Gems_Rsp)
    self.Handler_GemsNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_GEMS_NTF.cmd, self, self.recv_WP_Gems_Update_Ntf)
    self.Handler_GemsReward = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_OBTAIN_GEMS_NTF.cmd, self, self.recv_WP_Gems_Reward_Ntf)
    self.Handler_GemsEvolve_Ntf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_GEM_EVOLVE_NTF.cmd, self, self.recv_WP_Gems_Evolve_Ntf)
    self.Handler_GemsEvolve_Rsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_GEM_EVOLVE_RSP.cmd, self, self.recv_WP_Gems_Evolve_Rsp)
    self.Handler_GemsMerge_Ntf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_GEM_MERGE_NTF.cmd, self, self.recv_WP_Gems_Merge_Ntf)
    self.Handler_GemsMerge_Rsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_GEM_MERGE_RSP.cmd, self, self.recv_WP_Gems_Merge_Rsp)
    self.Handler_GemSelectReward = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_CHOOSE_AWARD.cmd, self, self.recv_WP_GemSelectReward)
    self.Handler_GemAutoEquip = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_GEM_AUTO_EQUIP_RSP.cmd, self, self.recv_WP_GemAutoEquip)
  end
  self.SortOrder = 1
  self.Filter = {}
  self.CurGemData = {}
  self.RecommendGemTable = {}
  self._synthesis_gem_map = {}
  self._evolution_gem_map = {}
  self._gem_table = {}
  self._gem_param_table = {}
  self.gem_paramtable_dataTable = {}
  self.C_WPGemTypeConfig = {}
  self._templateTeamGemData = {}
  self.MaxTeamMember = 4
end

function s_WP_GD_GemSystem:OnInitialize()
  self:ClearAllGems()
  self._gem_data_ready = false
  self:InitGemTable()
  self:InitParamTable()
  self:InitGemFilter()
  self:InitOtherSystem()
  self:_initTemplate()
  if not self:IsInWantedPosterModule() then
    return
  end
  self:Send_ReqGemUpdate()
end

function s_WP_GD_GemSystem:OnActive()
  if self.AwardGemData.ID ~= nil then
    self.Delegate_GemSelectData:Broadcast(self.AwardGemData)
  end
end

function s_WP_GD_GemSystem:_initTemplate()
  local max_gem_val = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_GemGlobalConfig, "MaxGemPerCharacter")
  local Value = math.tointeger(max_gem_val)
  if not Value then
    _SP.Logger.Log("s_CSM_PDD_GemData:_initGemConfig MaxGem's Value is not a integer. Value: %s", max_gem_val)
  else
    self.MaxGemNum = Value
  end
  for i = 1, self.MaxTeamMember do
    self._templateTeamGemData[i] = {}
    for j = 1, self.MaxGemNum do
      self._templateTeamGemData[i][j] = {
        GemID = 0,
        GemState = _SP.MsgEnum.EnmGemState.EMPTY
      }
    end
  end
end

function s_WP_GD_GemSystem:InitOtherSystem()
  if not self:IsInWantedPosterModule() then
    return
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_WP_GD_GemSystem:InitOtherSystem PlayerDetailDataModule is nil")
    return
  end
  self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if not self.WantedPosterGameplayModule then
    _SP.Logger.LogWarn("s_WP_GD_GemSystem:InitOtherSystem WantedPosterGameplay is nil")
    return
  end
  self.GemSystem = self.PlayerDetailDataModule:GetSubModuleSystem("GemData")
  if not self.GemSystem then
    _SP.Logger.Log("s_WP_GD_GemSystem:ApplyRecommendGem_WantedPoster GemSystem is nil")
  end
  self.TeamDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not self.TeamDataSystem then
    _SP.Logger.Log("s_WP_GD_GemSystem:ApplyRecommendGem_WantedPoster TeamDataSystem is nil")
  end
  self.DelegateHandle_TmpTeamGemDataChange = self.PlayerDetailDataModule:RegisterOnTmpTeamGemDataChange(self, self.OnTmpTeamGemDataChange)
  self.CompendiumModule = self:GetOtherSubModule("Compendium")
  if self.CompendiumModule then
    self.CompendiumDataReadyBindID = self.CompendiumModule:RegisterCompendiumDataReadyEvent(self, self.OnCompendiumDataReady)
    self.CompendiumEntryChangedBindID = self.CompendiumModule:RegisterCompendiumEntryChangedEvent(self, self.OnCompendiumEntriesChanged)
  else
    _SP.Logger.LogWarn("s_WP_GD_GemSystem:InitOtherSystem Compendium is nil")
  end
end

function s_WP_GD_GemSystem:OnUnInitialize()
  self:Clean()
  if self.PlayerDetailDataModule and self.DelegateHandle_TmpTeamGemDataChange then
    self.PlayerDetailDataModule:UnRegisterOnTmpTeamGemDataChange(self.DelegateHandle_TmpTeamGemDataChange)
    self.DelegateHandle_TmpTeamGemDataChange = nil
  end
  if self.CompendiumModule and self.CompendiumDataReadyBindID then
    self.CompendiumModule:UnRegisterCompendiumDataReadyEvent(self.CompendiumDataReadyBindID)
    self.CompendiumDataReadyBindID = nil
  end
  if self.CompendiumModule and self.CompendiumEntryChangedBindID then
    self.CompendiumModule:UnRegisterCompendiumEntryChangedEvent(self.CompendiumEntryChangedBindID)
    self.CompendiumEntryChangedBindID = nil
  end
  if self.Handler_GemsRsp then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_GemsRsp)
    self.Handler_GemsRsp = nil
  end
  if self.Handler_GemsNtf then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_GemsNtf)
    self.Handler_GemsNtf = nil
  end
  if self.Handler_GemsReward then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_GemsReward)
    self.Handler_GemsReward = nil
  end
  if self.Handler_GemsEvolve_Ntf then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_GemsEvolve_Ntf)
    self.Handler_GemsEvolve_Ntf = nil
  end
  if self.Handler_GemsEvolve_Rsp then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_GemsEvolve_Rsp)
    self.Handler_GemsEvolve_Rsp = nil
  end
  if self.Handler_GemsMerge_Ntf then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_GemsMerge_Ntf)
    self.Handler_GemsMerge_Ntf = nil
  end
  if self.Handler_GemsMerge_Rsp then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_GemsMerge_Rsp)
    self.Handler_GemsMerge_Rsp = nil
  end
  if self.Handler_GemSelectReward then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_GemSelectReward)
    self.Handler_GemSelectReward = nil
  end
  if self.Handler_GemAutoEquip then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_GemAutoEquip)
    self.Handler_GemAutoEquip = nil
  end
  if self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  self.CompendiumModule = nil
  self.PlayerDetailDataModule = nil
  self.WantedPosterGameplayModule = nil
  self.GemSystem = nil
  self.TeamDataSystem = nil
  self._gem_data_ready = false
end

function s_WP_GD_GemSystem:OnInitializeNetworkData()
end

function s_WP_GD_GemSystem:Send_ReqGemUpdate()
  if _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.WantedPoster then
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_GEMS_REQ, {}, false)
  return true
end

function s_WP_GD_GemSystem:onDisConnected()
  self.IsDisconnected = true
end

function s_WP_GD_GemSystem:onEstablished()
  if not self:IsInWantedPosterModule() then
    return
  end
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WantedPosterGameplayModule and WantedPosterGameplayModule:HasSettlementFinished() == true then
    _SP.Logger.Log("s_WP_GD_GemSystem: s_WP_GD_GemSystem:onEstablished: WantedPosterGameplay settlement finished, return.")
    return
  end
  if self.IsDisconnected then
    self.IsDisconnected = false
    self:Send_ReqGemUpdate()
  end
end

function s_WP_GD_GemSystem:InitGemFilter()
  self.FilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WPGemFilter)
  for _, gemData in pairs(self.FilterTable) do
    self.Filter[gemData.ID] = {}
  end
  self.C_WPGemTypeConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WPGemTypeConfig)
end

function s_WP_GD_GemSystem:InitGemTable()
  self._synthesis_gem_map = {}
  self._evolution_gem_map = {}
  self._gem_table = {}
  self._gem_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPGem)
end

function s_WP_GD_GemSystem:GetGemTableData(id)
  return self._gem_table[id] or nil
end

function s_WP_GD_GemSystem:InitParamTable()
  local dataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WPGemLevelParam)
  self._gem_param_table = {}
  self.gem_paramtable_dataTable = {}
  for _, gemParamData in pairs(dataTable) do
    if self._gem_param_table[gemParamData.GemID] == nil then
      self._gem_param_table[gemParamData.GemID] = {}
    end
    if nil == self._gem_param_table[gemParamData.GemID][gemParamData.Index] then
      self._gem_param_table[gemParamData.GemID][gemParamData.Index] = {}
    end
    if not self.gem_paramtable_dataTable[gemParamData.GemID] then
      self.gem_paramtable_dataTable[gemParamData.GemID] = {}
    end
    local gemLevelParam = {
      ID = gemParamData.ID,
      GemID = gemParamData.GemID,
      Index = gemParamData.Index,
      GemLevel = 0,
      ParamList = {}
    }
    for level = 1, 10 do
      local paramValue = gemParamData["ParamLevel" .. tostring(level)] or 0
      self._gem_param_table[gemParamData.GemID][gemParamData.Index][level] = {
        format = gemParamData.Format,
        paramValue = paramValue
      }
      gemLevelParam.ParamList[#gemLevelParam.ParamList + 1] = paramValue
    end
    table.insert(self.gem_paramtable_dataTable[gemParamData.GemID], gemLevelParam)
  end
end

function s_WP_GD_GemSystem:InitRecommendGemTable()
  self.RecommendGemTable = {}
  local dataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WPGemRecommend)
  for _, gemData in pairs(dataTable) do
    if not self.RecommendGemTable[gemData.Character] then
      self.RecommendGemTable[gemData.Character] = {}
    end
    if not self.RecommendGemTable[gemData.Character][gemData.Type] then
      self.RecommendGemTable[gemData.Character][gemData.Type] = {}
    end
    self.RecommendGemTable[gemData.Character][gemData.Type] = gemData.RecommendGem
  end
end

function s_WP_GD_GemSystem:GetRecommendGemTableData(CharacterID)
  if not CharacterID then
    return nil
  end
  if self.RecommendGemTable[CharacterID] == nil then
    return nil
  end
  return self.RecommendGemTable[CharacterID]
end

function s_WP_GD_GemSystem:AddGem(Data)
  local gemData = {}
  gemData.gem_id = Data.gem_id or 0
  gemData.level = Data.level or 0
  gemData.slot = 0
  gemData.is_new_compendium = Data.is_new_compendium == true
  self._gem_data_map[gemData.gem_id] = gemData
  _SP.Logger.Log("s_WP_GD_GemSystem:AddGem: Add gem id=%s, level=%s", tostring(gemData.gem_id), tostring(gemData.level))
end

function s_WP_GD_GemSystem:IsGemDataReady()
  return self._gem_data_ready == true
end

function s_WP_GD_GemSystem:IsGemOwnedForChainDisplay(GemID)
  if not self:IsInWantedPosterModule() or not self:IsGemDataReady() then
    return false
  end
  return self:GetGemInBag(GemID) ~= nil
end

function s_WP_GD_GemSystem:RemoveGem(id)
  if self._gem_data_map[id] == nil then
    _SP.Logger.Log("s_WP_GD_GemSystem:RemoveGem: Gem data not found for id = %s", tostring(id))
    return false
  end
  self._gem_data_map[id] = nil
  _SP.Logger.Log("s_WP_GD_GemSystem:RemoveGem: Remove gem id=%s", tostring(id))
  return true
end

function s_WP_GD_GemSystem:UpdateGem(Data)
  local gemData = Data or {}
  gemData.gem_id = gemData.gem_id or 0
  gemData.level = gemData.level or 0
  if self._gem_data_map[gemData.gem_id] == nil then
    self:AddGem(gemData)
    return true
  end
  self._gem_data_map[gemData.gem_id].level = gemData.level
  _SP.Logger.Log("s_WP_GD_GemSystem:UpdateGem: Update gem id=%s, level=%s", tostring(gemData.gem_id), tostring(gemData.level))
  return true
end

function s_WP_GD_GemSystem:GetGemLevel(gem_id)
  local gem_data = self:GetGemData(gem_id)
  if nil == gem_data then
    return nil
  end
  return gem_data.level
end

function s_WP_GD_GemSystem:GetGemData(gem_id)
  if not gem_id or gem_id <= 0 then
    return nil
  end
  local gem_data = self._gem_data_map[gem_id]
  if nil == gem_data then
    _SP.Logger.Log("s_WP_GD_GemSystem:GetGem: Gem data not found for id = %s", tostring(gem_id))
    return nil
  end
  return gem_data
end

function s_WP_GD_GemSystem:GetAllGems()
  local out_gem_list = {}
  _SP.DeepCopyTable(self._gem_data_map, out_gem_list)
  return out_gem_list
end

function s_WP_GD_GemSystem:GetAllGems_Sort()
  self:SortGemList()
  local out_gem_list = {}
  _SP.DeepCopyTable(self._gem_sorted_list, out_gem_list)
  return out_gem_list
end

function s_WP_GD_GemSystem:HasGem(id)
  if type(id) ~= "number" then
    return false
  end
  return self._gem_data_map[id] ~= nil
end

function s_WP_GD_GemSystem:GetGemCount()
  return _SP.SPUtil.CountTableNum(self._gem_data_map)
end

function s_WP_GD_GemSystem:ClearAllGems()
  self._gem_data_map = {}
end

function s_WP_GD_GemSystem:Clean()
  self._synthesis_gem_map = {}
  self._evolution_gem_map = {}
  self._gem_table = {}
  self._gem_param_table = {}
  self._gem_data_map = {}
  self._gem_data_ready = false
  local Delegates = {
    self.Delegate_GemSelectData,
    self.Delegate_GemEvolutionData,
    self.Delegate_GemMergeData,
    self.Delegate_GemRandomData,
    self.Delegate_GemAutoEquipOff,
    self.Delegate_GemSelectData_Result,
    self.Delegate_GemEvolve_Result,
    self.Delegate_GemMerge_Result,
    self.Delegate_GemBagDataUpdate
  }
  for _, Delegate in ipairs(Delegates) do
    Delegate:RemoveAll()
  end
end

function s_WP_GD_GemSystem:IsGemLevelMax(gem_id)
  local gem_data = self:GetGemData(gem_id)
  if nil == gem_data then
    _SP.Logger.Log("s_WP_GD_GemSystem:GetGemLevelMax: Gem data not found for id = %s", tostring(gem_id))
    return false
  end
  local tableData = self._gem_table[gem_id]
  if nil == tableData then
    _SP.Logger.Log("s_WP_GD_GemSystem:GetGemLevelMax: Gem data not found for id = %s", tostring(gem_id))
    return false
  end
  return gem_data.level >= tableData.GemLevelMax
end

function s_WP_GD_GemSystem:GetEvolveGem(gem_id)
  if type(gem_id) ~= "number" then
    _SP.Logger.Log("s_WP_GD_GemSystem:GetEvolveGem: Invalid gem_id = %s", tostring(gem_id))
    return nil
  end
  if not self:IsGemLevelMax(gem_id) then
    return nil
  end
  local target_id = self._evolution_gem_map[gem_id] or nil
  return target_id
end

function s_WP_GD_GemSystem:GetSynthesizeGem(gem_id)
  local target_list = {}
  if type(gem_id) ~= "number" then
    _SP.Logger.Log("s_WP_GD_GemSystem:GetSynthesizeGem: Invalid gem_id = %s", tostring(gem_id))
    return target_list
  end
  local source2_map = self._synthesis_gem_map[gem_id]
  if source2_map then
    for source2, gem_list in pairs(source2_map) do
      for _, target_gem_id in ipairs(gem_list) do
        table.insert(target_list, target_gem_id)
      end
    end
  end
  for source1, source2_map in pairs(self._synthesis_gem_map) do
    if source1 ~= gem_id then
      local gem_list = source2_map[gem_id]
      if gem_list then
        for _, target_gem_id in ipairs(gem_list) do
          table.insert(target_list, target_gem_id)
        end
      end
    end
  end
  if 0 == _SP.SPUtil.CountTableNum(target_list) then
    return nil
  end
  return target_list
end

function s_WP_GD_GemSystem:GetGemLevelParam(gem_id, param_index)
  if self._gem_param_table[gem_id] == nil then
    _SP.Logger.Log("s_WP_GD_GemSystem:GetGemLevelParam: Gem param not found for gem_id = %s", tostring(gem_id))
    return nil
  end
  if self._gem_param_table[gem_id][param_index] == nil then
    _SP.Logger.Log("s_WP_GD_GemSystem:GetGemLevelParam: Param index not found for gem_id = %s, param_index = %s", tostring(gem_id), tostring(param_index))
    return nil
  end
  local level = self:GetGemData(gem_id).level
  return self._gem_param_table[gem_id][param_index][level]
end

function s_WP_GD_GemSystem:RegisterGemAutoEquipOffDataDelegate(luaObject, callback)
  return self.Delegate_GemAutoEquipOff:Register(luaObject, callback)
end

function s_WP_GD_GemSystem:UnRegisterGemAutoEquipOffDataDelegate(BindID)
  self.Delegate_GemAutoEquipOff:UnRegister(BindID)
end

function s_WP_GD_GemSystem:RegisterGemSelectDataDelegate(luaObject, callback)
  return self.Delegate_GemSelectData:Register(luaObject, callback)
end

function s_WP_GD_GemSystem:UnRegisterGemSelectDataDelegate(BindID)
  self.Delegate_GemSelectData:UnRegister(BindID)
end

function s_WP_GD_GemSystem:RegisterGemSelectData_ResultDelegate(luaObject, callback)
  return self.Delegate_GemSelectData_Result:Register(luaObject, callback)
end

function s_WP_GD_GemSystem:UnRegisterGemSelectData_ResultDelegate(BindID)
  self.Delegate_GemSelectData_Result:UnRegister(BindID)
end

function s_WP_GD_GemSystem:RegisterGemEvolutionDataDelegate(luaObject, callback)
  return self.Delegate_GemEvolutionData:Register(luaObject, callback)
end

function s_WP_GD_GemSystem:UnRegisterGemEvolutionDataDelegate(BindID)
  self.Delegate_GemEvolutionData:UnRegister(BindID)
end

function s_WP_GD_GemSystem:RegisterGemMergeDataDelegate(luaObject, callback)
  return self.Delegate_GemMergeData:Register(luaObject, callback)
end

function s_WP_GD_GemSystem:UnRegisterGemMergeDataDelegate(BindID)
  self.Delegate_GemMergeData:UnRegister(BindID)
end

function s_WP_GD_GemSystem:RegisterGemRandomDataDelegate(luaObject, callback)
  return self.Delegate_GemRandomData:Register(luaObject, callback)
end

function s_WP_GD_GemSystem:UnRegisterGemRandomDataDelegate(BindID)
  self.Delegate_GemRandomData:UnRegister(BindID)
end

function s_WP_GD_GemSystem:RegisterGemEvolveResultDataDelegate(luaObject, callback)
  return self.Delegate_GemEvolve_Result:Register(luaObject, callback)
end

function s_WP_GD_GemSystem:UnRegisterGemEvolveResultDataDelegate(BindID)
  self.Delegate_GemEvolve_Result:UnRegister(BindID)
end

function s_WP_GD_GemSystem:RegisterGemMergeResultDataDelegate(luaObject, callback)
  return self.Delegate_GemMerge_Result:Register(luaObject, callback)
end

function s_WP_GD_GemSystem:UnRegisterGemMergeResultDataDelegate(BindID)
  self.Delegate_GemMerge_Result:UnRegister(BindID)
end

function s_WP_GD_GemSystem:RegisterGemBagDataUpdateDelegate(luaObject, callback)
  return self.Delegate_GemBagDataUpdate:Register(luaObject, callback)
end

function s_WP_GD_GemSystem:UnRegisterGemBagDataUpdateDelegate(BindID)
  self.Delegate_GemBagDataUpdate:UnRegister(BindID)
end

function s_WP_GD_GemSystem:Confirm_AddGem_SelectEvt(awardID, gemID)
  self:Req_ConfirmAddGem_SelectEvt(awardID, gemID)
end

function s_WP_GD_GemSystem:Req_ConfirmAddGem_SelectEvt(awardID, gemID)
  _SP.Logger.LogFormat("s_WP_GD_GemSystem:Req_ConfirmAddGem_SelectEvt awardID:%q, gemID:%q", awardID, gemID)
  self.StepAwardID = awardID
  if self.StepAwardID == nil then
    _SP.Logger.LogWarn("s_WP_GD_GemSystem:Req_ConfirmAddGem_SelectEvt self.StepAwardID is nil")
    return
  end
  if nil == gemID then
    _SP.Logger.LogWarn("s_WP_GD_GemSystem:Req_ConfirmAddGem_SelectEvt gemID is nil")
    return
  end
  local ChooseRequestBody = {
    step_award_id = self.StepAwardID,
    award = gemID
  }
  _SP.Logger.LogFormat("s_WP_GD_GemSystem:Req_ConfirmAddGem_SelectEvt, step_award_id=%q, award=%q", ChooseRequestBody.step_award_id, ChooseRequestBody.award)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_CHOOSE_AWARD, ChooseRequestBody, true)
end

function s_WP_GD_GemSystem:Event_NewGemSelect(EventGemInfo)
  _SP.Logger.Log("s_WP_GD_GemSystem:Event_NewGemSelect ")
  if nil == EventGemInfo then
    _SP.Logger.LogWarn("s_WP_C_Creature:s_WP_GD_GemSystem Param is nil")
    return
  end
  self.AwardGemData = {}
  local formatGemInfo = _SP.SPUtil.clone(EventGemInfo, false)
  for _, AwardInfo in pairs(formatGemInfo) do
    AwardInfo.GemList = {}
    local index = 1
    for i = 1, 3 do
      local GemData = {
        gem_id = AwardInfo.AwardIDList[index],
        level = 1,
        triggered_bonus = false,
        bonus_level = AwardInfo.AwardIDList[index + 2],
        isNew = true,
        is_new_compendium = false
      }
      local triggered = AwardInfo.AwardIDList[index + 1]
      if 0 ~= triggered then
        GemData.triggered_bonus = true
      end
      local gem = self:GetGemData(GemData.gem_id)
      if gem then
        GemData.isNew = false
        GemData.level = gem.level
      else
        local gemTableData = self:GetGemTableData(GemData.gem_id)
        if gemTableData then
          GemData.level = gemTableData.GemLevelDefault
        end
      end
      local bIsNewCompendium, bCompendiumStateAvailable = self.ParentSubModule:IsGemNewForCompendium(GemData.gem_id)
      if bCompendiumStateAvailable then
        GemData.is_new_compendium = bIsNewCompendium
      end
      AwardInfo.GemList[i] = GemData
      index = index + 3
    end
    self.AwardGemData = AwardInfo
  end
  if nil ~= self.AwardGemData then
    self.Delegate_GemSelectData:Broadcast(self.AwardGemData)
  else
    _SP.Logger.LogError("s_WP_GD_GemSystem:Event_NewGemSelect formatGemInfo")
  end
end

function s_WP_GD_GemSystem:_RefreshAwardGemCompendiumState()
  local GemList = self.AwardGemData and self.AwardGemData.GemList
  if type(GemList) ~= "table" then
    return false
  end
  local bChanged = false
  for _, GemData in ipairs(GemList) do
    local bIsNewCompendium, bCompendiumStateAvailable = self.ParentSubModule:IsGemNewForCompendium(GemData.gem_id)
    if bCompendiumStateAvailable and GemData.is_new_compendium ~= bIsNewCompendium then
      GemData.is_new_compendium = bIsNewCompendium
      bChanged = true
    end
  end
  return bChanged
end

function s_WP_GD_GemSystem:OnCompendiumDataReady()
  if self:_RefreshAwardGemCompendiumState() then
    self.Delegate_GemSelectData:Broadcast(self.AwardGemData)
  end
end

function s_WP_GD_GemSystem:OnCompendiumEntriesChanged()
  if self:_RefreshAwardGemCompendiumState() then
    self.Delegate_GemSelectData:Broadcast(self.AwardGemData)
  end
end

function s_WP_GD_GemSystem:recv_WP_GemSelectReward(msg)
  _SP.Logger.Log("s_WP_GD_GemSystem:recv_WP_GemSelectReward result = %q,msg.finish = %q", msg.result, msg.finish)
  local dataChange = false
  if 0 == msg.result and self.AwardGemData.ID == msg.step_award_id then
    dataChange = true
  end
  local isFinish = msg.finish
  if dataChange then
    self.Delegate_GemSelectData_Result:Broadcast(isFinish)
  end
end

function s_WP_GD_GemSystem:RegisterGemSlotDataDelegate(luaObject, callback)
  return self.Delegate_GemSlotData:Register(luaObject, callback)
end

function s_WP_GD_GemSystem:UnRegisterGemSlotDataDelegate(BindID)
  self.Delegate_GemSlotData:UnRegister(BindID)
end

function s_WP_GD_GemSystem:SortGem()
  self._gem_sorted_list = {}
  for gem_id, gemData in pairs(self._gem_data_map) do
    self._gem_sorted_list[#self._gem_sorted_list + 1] = gemData
  end
end

function s_WP_GD_GemSystem:SetSortOrder(order)
  self.SortOrder = order
  self:GemData_Sort()
  local out_gem_list = {}
  _SP.DeepCopyTable(self._gem_sorted_list, out_gem_list)
  return out_gem_list
end

function s_WP_GD_GemSystem:GetSortOrder()
  return self.SortOrder
end

function s_WP_GD_GemSystem:GemData_Sort()
  if 0 == self.SortOrder then
    table.sort(self._gem_sorted_list, function(a, b)
      return a.Level < b.Level
    end)
  else
    table.sort(self._gem_sorted_list, function(a, b)
      return a.Level > b.Level
    end)
  end
end

function s_WP_GD_GemSystem:SetGemFilter(filterType, GemType)
  self.Filter[filterType] = GemType
  return self:GetAllGems()
end

function s_WP_GD_GemSystem:GetGemFilter()
  return self.Filter
end

function s_WP_GD_GemSystem:GemData_Filter()
  for FilterType, GemType in pairs(self.Filter) do
    self:FilterGemByType(FilterType)
  end
end

function s_WP_GD_GemSystem:FilterGemByType(filterType)
  local filterData = self.Filter[filterType]
  local filterTable = {}
  if _SP.SPUtil.CountTableNum(filterData) > 0 then
    for _, gemData in pairs(self._gem_sorted_list) do
      local tableData = self._gem_table[gemData.id]
      if tableData then
        local isMatch = false
        if filterType == _SP.DataManager.DataEnumTypeConfig.EFilterType.GemType then
          for _, filterValue in pairs(filterData) do
            local gemTypeData = self.C_WPGemTypeConfig[filterValue]
            if gemTypeData and tableData.GemType == gemTypeData.GemType then
              isMatch = true
              break
            end
          end
        elseif filterType == _SP.DataManager.DataEnumTypeConfig.EFilterType.GemTag and tableData.GemTag then
          for _, filterValue in pairs(filterData) do
            if tableData.GemTag == filterValue then
              isMatch = true
              break
            end
            if isMatch then
              break
            end
          end
        end
        if isMatch then
          filterTable[#filterTable + 1] = gemData
        end
      end
    end
  end
  if _SP.SPUtil.CountTableNum(filterTable) > 0 then
    self._gem_sorted_list = filterTable
  end
end

function s_WP_GD_GemSystem:recv_WP_Gems_Rsp(msg)
  if 0 ~= msg.result then
    _SP.Logger.Log("s_WP_GD_GemSystem:recv_WP_Gems result = %q", msg.result)
    return
  end
  self._gem_data_map = {}
  for _, gemData in pairs(msg.gems) do
    self:AddGem(gemData)
    _SP.Logger.Log("s_WP_GD_GemSystem:recv_WP_Gems AddGemData gem_id = %s gem_level = %s", tostring(gemData.gem_id), tostring(gemData.level))
  end
  self._gem_data_ready = true
  self:UpdateBagGemDataState()
end

function s_WP_GD_GemSystem:SortGemList()
  self._gem_sorted_list = {}
  for _, gemData in pairs(self._gem_data_map) do
    self._gem_sorted_list[#self._gem_sorted_list + 1] = gemData
  end
  local gem_table = self._gem_table
  table.sort(self._gem_sorted_list, function(a, b)
    if a.level ~= b.level then
      return a.level > b.level
    end
    local sortA = gem_table[a.gem_id] and gem_table[a.gem_id].SortID or 0
    local sortB = gem_table[b.gem_id] and gem_table[b.gem_id].SortID or 0
    return sortA < sortB
  end)
end

function s_WP_GD_GemSystem:UpdateBagGemDataState()
  if _SP.SPUtil.CountTableNum(self._gem_data_map) <= 0 then
    return
  end
  if not self.WantedPosterGameplayModule or not self.GemSystem then
    return
  end
  local teamIndex = self.WantedPosterGameplayModule:GetWPEntryID()
  local gemDataMap = self.GemSystem:GetTmpGemMapData(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, teamIndex)
  if gemDataMap then
    self:ResetAllGemLevel()
    for GemData, CharacterIndex in pairs(gemDataMap) do
      if self._gem_data_map[GemData] then
        self._gem_data_map[GemData].slot = CharacterIndex
      end
    end
  end
  self.Delegate_GemBagDataUpdate:Broadcast()
end

function s_WP_GD_GemSystem:ResetAllGemLevel()
  for id, GemData in pairs(self._gem_data_map) do
    GemData.slot = 0
  end
end

function s_WP_GD_GemSystem:recv_WP_Gems_Update_Ntf(msg)
  self._gem_data_map = {}
  for _, gemData in pairs(msg.gems) do
    self:AddGem(gemData)
    _SP.Logger.Log("s_WP_GD_GemSystem:recv_WP_Gems_Update AddGemData gem_id = %s gem_level = %s", tostring(gemData.gem_id), tostring(gemData.level))
  end
  self._gem_data_ready = true
  self:UpdateBagGemDataState()
end

function s_WP_GD_GemSystem:recv_WP_Gems_Reward_Ntf(Msg)
  _SP.Logger.Log("s_WP_GD_GemSystem:recv_WP_Gems_Reward_Ntf")
  if Msg.type ~= _SP.DataManager.DataEnumTypeConfig.EWantedAwardType.AddGemRandom then
    return
  end
  local NewGemIDSet = self:BuildNewGemIDSet(Msg.gems, Msg.new_gem_ids)
  self:Broadcast_GemDataOrSlot(Msg.gems, NewGemIDSet)
end

function s_WP_GD_GemSystem:BuildNewGemIDSet(GemList, NewGemIDs)
  local ResultGemIDSet = {}
  for _, GemData in pairs(type(GemList) == "table" and GemList or {}) do
    local GemID = math.tointeger(tonumber(GemData and GemData.gem_id) or 0)
    if GemID and GemID > 0 then
      ResultGemIDSet[GemID] = true
    end
  end
  local NewGemIDSet = {}
  for _, RawGemID in ipairs(type(NewGemIDs) == "table" and NewGemIDs or {}) do
    local GemID = math.tointeger(tonumber(RawGemID) or 0)
    if not GemID or GemID <= 0 then
      _SP.Logger.Log("s_WP_GD_GemSystem:BuildNewGemIDSet ignore invalid new gem id=%s", tostring(RawGemID))
    elseif not ResultGemIDSet[GemID] then
      _SP.Logger.Log("s_WP_GD_GemSystem:BuildNewGemIDSet ignore non-result new gem id=%s", tostring(GemID))
    elseif NewGemIDSet[GemID] then
      _SP.Logger.Log("s_WP_GD_GemSystem:BuildNewGemIDSet ignore duplicate new gem id=%s", tostring(GemID))
    else
      NewGemIDSet[GemID] = true
    end
  end
  return NewGemIDSet
end

function s_WP_GD_GemSystem:Broadcast_GemDataOrSlot(DataList, NewGemIDSet)
  local GemRewardList_Slot = {}
  for _, GemData in pairs(DataList or {}) do
    local NormalizedGemData = {
      gem_id = GemData.gem_id or 0,
      level = GemData.level or 0,
      triggered_bonus = GemData.triggered_bonus == true,
      bonus_level = GemData.bonus_level or 0,
      is_new_compendium = NewGemIDSet and NewGemIDSet[GemData.gem_id] == true or false
    }
    _SP.Logger.Log("s_WP_GD_GemSystem:recv_WP_Gems_Reward AddGemData gem_id = %s gem_level = %s", tostring(NormalizedGemData.gem_id), tostring(NormalizedGemData.level))
    GemRewardList_Slot[NormalizedGemData.gem_id] = NormalizedGemData
    self:AddGem(NormalizedGemData)
  end
  if _SP.SPUtil.CountTableNum(GemRewardList_Slot) > 0 then
    self.Delegate_GemRandomData:Broadcast(GemRewardList_Slot)
  end
end

function s_WP_GD_GemSystem:recv_WP_Gems_Evolve_Ntf(msg)
  _SP.Logger.Log("s_WP_GD_GemSystem:recv_WP_Gems_Evolve_Ntf ")
  self.CurEvolveList = {}
  for _, evolveData in pairs(msg.evolve_list) do
    self.CurEvolveList[evolveData.src_gem_id] = evolveData.target_gem_id
  end
  self.Delegate_GemEvolutionData:Broadcast(self.CurEvolveList)
end

function s_WP_GD_GemSystem:send_WP_Gems_Evolve(gem_id, target_gem_id)
  local evoinfo = {src_gem_id = gem_id, target_gem_id = target_gem_id}
  local reqBody = {evolve_info = evoinfo}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_GEM_EVOLVE_REQ, reqBody, true)
  _SP.Logger.Log("s_WP_GD_GemSystem:send_WP_Gems_Evolve gem_id = %s target_gem_id = %s", tostring(gem_id), tostring(target_gem_id))
end

function s_WP_GD_GemSystem:recv_WP_Gems_Evolve_Rsp(msg)
  _SP.Logger.Log("s_WP_GD_GemSystem:recv_WP_Gems_Evolve_Rsp result = %q", msg.result)
  local EvolveData = {}
  EvolveData.is_finish = msg.is_finish or false
  if 0 ~= msg.result then
    self.Delegate_GemEvolve_Result:Broadcast(EvolveData)
    return
  end
  EvolveData.src_gem_id = msg.src_gem_id
  EvolveData.target_gem_info = msg.target_gem_info
  self.CurEvolveList = {}
  self.Delegate_GemEvolve_Result:Broadcast(EvolveData)
end

function s_WP_GD_GemSystem:Confirm_GemEvolution_SelectEvt(gem_id)
  local target_gem_id = self.CurEvolveList[gem_id]
  if not target_gem_id then
    _SP.Logger.Log("s_WP_GD_GemSystem:Confirm_GemEvolution_SelectEvt target_gem_id = %s", tostring(target_gem_id))
    return
  end
  self:send_WP_Gems_Evolve(gem_id, target_gem_id)
end

function s_WP_GD_GemSystem:recv_WP_Gems_Merge_Ntf(msg)
  _SP.Logger.Log("s_WP_GD_GemSystem:recv_WP_Gems_Merge_Ntf ")
  self.CurMergeList = {}
  for _, mergeInfo in pairs(msg.merge_list or {}) do
    if self:_IsMergeCandidateValid(mergeInfo) then
      local mergeData = {
        material_gem_ids = {}
      }
      for _, material_gem_id in ipairs(mergeInfo.material_gem_ids) do
        table.insert(mergeData.material_gem_ids, material_gem_id)
      end
      self.CurMergeList[mergeInfo.target_gem_id] = mergeData
    end
  end
  self.Delegate_GemMergeData:Broadcast(self.CurMergeList)
end

function s_WP_GD_GemSystem:_IsMergeCandidateValid(MergeInfo)
  local TargetGemID = MergeInfo and math.tointeger(tonumber(MergeInfo.target_gem_id) or 0)
  local MaterialGemIDs = MergeInfo and MergeInfo.material_gem_ids
  if not TargetGemID or TargetGemID <= 0 or type(MaterialGemIDs) ~= "table" or 2 ~= #MaterialGemIDs or MaterialGemIDs[1] == MaterialGemIDs[2] then
    _SP.Logger.LogWarn("s_WP_GD_GemSystem:_IsMergeCandidateValid invalid candidate, target=%s", tostring(TargetGemID))
    return false
  end
  local GemConfig = self:GetGemTableData(TargetGemID)
  local ConfigSourceGemIDs = GemConfig and GemConfig.GemSource
  if not GemConfig or GemConfig.ModeType ~= GemModeType.Synthesis or type(ConfigSourceGemIDs) ~= "table" or 2 ~= #ConfigSourceGemIDs or ConfigSourceGemIDs[1] == ConfigSourceGemIDs[2] then
    _SP.Logger.LogWarn("s_WP_GD_GemSystem:_IsMergeCandidateValid invalid merge config, target=%s", tostring(TargetGemID))
    return false
  end
  local bMatchesConfig = MaterialGemIDs[1] == ConfigSourceGemIDs[1] and MaterialGemIDs[2] == ConfigSourceGemIDs[2] or MaterialGemIDs[1] == ConfigSourceGemIDs[2] and MaterialGemIDs[2] == ConfigSourceGemIDs[1]
  if not bMatchesConfig then
    _SP.Logger.LogWarn("s_WP_GD_GemSystem:_IsMergeCandidateValid material mismatch, target=%s", tostring(TargetGemID))
    return false
  end
  return true
end

function s_WP_GD_GemSystem:send_WP_Gems_Merge(mergeData)
  local msg = {merge_info = mergeData}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_GEM_MERGE_REQ, msg, true)
  _SP.Logger.Log("s_WP_GD_GemSystem:Confirm_GemMerge_SelectEvt target_gem_id = %s material_gem_ids = %s", tostring(mergeData.target_gem_id), tostring(mergeData.material_gem_ids))
end

function s_WP_GD_GemSystem:Confirm_GemMerge_SelectEvt(target_gem_id)
  local CachedMergeData = self.CurMergeList[target_gem_id]
  if not CachedMergeData then
    _SP.Logger.LogWarn("s_WP_GD_GemSystem:Confirm_GemMerge_SelectEvt candidate not found, target=%s", tostring(target_gem_id))
    return
  end
  local mergeData = {
    target_gem_id = target_gem_id,
    material_gem_ids = CachedMergeData.material_gem_ids
  }
  if not self:_IsMergeCandidateValid(mergeData) then
    return
  end
  self:send_WP_Gems_Merge(mergeData)
end

function s_WP_GD_GemSystem:recv_WP_Gems_Merge_Rsp(msg)
  _SP.Logger.Log("s_WP_GD_GemSystem:recv_WP_Gems_Merge_Rsp result = %q", msg.result)
  local MergeData = {}
  MergeData.is_finish = msg.is_finish or false
  if 0 ~= msg.result then
    self.Delegate_GemMerge_Result:Broadcast(MergeData)
    return
  end
  self.CurMergeList = {}
  MergeData.merge_info = msg.merge_info
  MergeData.target_gem_info = msg.target_gem_info
  self.Delegate_GemMerge_Result:Broadcast(MergeData)
end

function s_WP_GD_GemSystem:GetCurCharacterGemParams(ist_id)
  local paramTable = {}
  if self.PlayerDetailDataModule then
    local curTeamData = self.PlayerDetailDataModule:GetCurrentTeamCharacterInstIDsConst()
    if curTeamData then
      for index, instID in pairs(curTeamData) do
        if instID == ist_id then
          local gemInfo = self:GetTmpTeamGemData_WantedPoster()
          if gemInfo and gemInfo[index] then
            for _, param in pairs(gemInfo[index]) do
              if not paramTable[param.GemID] then
                paramTable[param.GemID] = {}
              end
              paramTable[param.GemID] = self:getGemParamValue(param.GemID)
            end
          end
          break
        end
      end
    end
  end
  return paramTable
end

function s_WP_GD_GemSystem:getGemParamValue(gemID)
  local gemParam = {}
  local gemLevel = self:GetGemLevel(gemID)
  local gemTableData = self.gem_paramtable_dataTable[gemID]
  if gemTableData then
    for id, gemParamData in pairs(gemTableData) do
      gemParamData.GemLevel = gemLevel
    end
    gemParam[#gemParam + 1] = gemTableData
  end
  return gemParam
end

function s_WP_GD_GemSystem:GetGemInBag(gem_id)
  if not (self:IsInWantedPosterModule() and self:IsGemDataReady() and self.WantedPosterGameplayModule) or not self.GemSystem then
    return nil
  end
  local res
  local cutTeamID = self.WantedPosterGameplayModule:GetWPEntryID()
  local tmpGemMapData = self.GemSystem:GetTmpGemMapData(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, cutTeamID)
  if tmpGemMapData and tmpGemMapData[gem_id] then
    return tmpGemMapData[gem_id]
  end
  local gemData = self._gem_data_map[gem_id]
  if gemData then
    return 0
  end
  return res
end

function s_WP_GD_GemSystem:GetGemLevelParamByLevel(gem_id, level)
  local gemParam = {}
  local gemTableData = self._gem_param_table[gem_id]
  if gemTableData then
    for index, gemParamData in pairs(gemTableData) do
      if gemParamData[level] then
        gemParam[index] = gemParamData[level]
      end
    end
  end
  return gemParam
end

function s_WP_GD_GemSystem:GetTmpTeamGemData_WantedPoster()
  if not self:IsInWantedPosterModule() then
    return nil
  end
  local roomID = self.WantedPosterGameplayModule:GetWPEntryID()
  local gemData = self.PlayerDetailDataModule:GetTeamGemDataConst_Tmp(roomID, _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED)
  return gemData
end

function s_WP_GD_GemSystem:ApplyRecommendGem_WantedPoster()
  if self.WantedPosterGameplayModule:GetWantedMode() ~= _SP.DataManager.DataEnumTypeConfig.WantedModeType.HilbertHotel then
    return false
  end
  local teamIndex = self.WantedPosterGameplayModule:GetWPEntryID()
  local ConstTeamData = self.TeamDataSystem:GetCurrentTeamCharacterCharacterIDsConst()
  if not ConstTeamData then
    _SP.Logger.Log("s_CSM_PDD_GemData:ApplyRecommendGem_WantedPoster TeamIndex invalid. No such team. TeamIndex: %d", teamIndex)
    return false
  end
  local roomID = self.WantedPosterGameplayModule:GetWantedPosterTypeID()
  local RecommendTeamGemData = self:_getValidRecommendGem_WantedPoster(ConstTeamData, roomID)
  self.GemSystem:_getWantedPosterTeamGemState(ConstTeamData, RecommendTeamGemData)
  local ServerGemData = self.GemSystem:_toServerData(RecommendTeamGemData)
  self.TeamDataSystem:SetGemData_TmpTeam(teamIndex, _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, ServerGemData, true)
  return true
end

function s_WP_GD_GemSystem:_getValidRecommendGem_WantedPoster(ConstTeamData, roomID)
  _SP.Logger.Log("s_CSM_PDD_GemData:_getValidRecommendGem_WantedPoster")
  local GemRecommendTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, roomID)
  local gemLimit = GemRecommendTable.GemLimit
  local TeamGemsData = {}
  _SP.DeepCopyTable(self._templateTeamGemData, TeamGemsData)
  local ConstCharacterIDs = ConstTeamData
  local CharacterIDToIndex = self.GemSystem:_getCharacterIDToIndex(ConstCharacterIDs)
  self.TeamGemSlot = {}
  for _, CharacterID in pairs(ConstCharacterIDs) do
    if CharacterID then
      local CharacterIndex = CharacterIDToIndex[CharacterID]
      local RecommendGemTableData = self:GetRecommendGemTableData(CharacterID)
      if RecommendGemTableData then
        local characterRecommendGemData = {}
        local limitCount = 0
        if 1 == CharacterIndex then
          characterRecommendGemData = RecommendGemTableData[1]
          limitCount = gemLimit[1]
        else
          characterRecommendGemData = RecommendGemTableData[0]
          limitCount = gemLimit[CharacterIndex]
        end
        local gemIndex = 1
        for index, GemID in pairs(characterRecommendGemData) do
          if limitCount < gemIndex then
            break
          end
          local isExist = self:_CheckTeamGem(GemID)
          if not isExist then
            local curGemData = self:GetGemData(GemID)
            if curGemData then
              if not TeamGemsData[CharacterIndex] then
                TeamGemsData[CharacterIndex] = {}
              end
              if not TeamGemsData[CharacterIndex][gemIndex] then
                TeamGemsData[CharacterIndex][gemIndex] = {}
              end
              TeamGemsData[CharacterIndex][gemIndex].GemID = GemID
              gemIndex = gemIndex + 1
              self.TeamGemSlot[GemID] = CharacterIndex
            end
          end
        end
      end
    end
  end
  return TeamGemsData
end

function s_WP_GD_GemSystem:_CheckTeamGem(gemID)
  if not self.TeamGemSlot[gemID] then
    return false
  end
  return true
end

function s_WP_GD_GemSystem:ApplyGem_WantedPoster(CharacterIndex, SlotIndex, GemID, ExchangeCharacterIndex, ExchangeSlotIndex)
  if not self.GemSystem then
    return false
  end
  if self.WantedPosterGameplayModule:GetWantedMode() ~= _SP.DataManager.DataEnumTypeConfig.WantedModeType.HilbertHotel then
    return false
  end
  local teamIndex = self.WantedPosterGameplayModule:GetWPEntryID()
  self.GemSystem:ApplyGem_WantedPoster(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, teamIndex, CharacterIndex, SlotIndex, GemID, ExchangeCharacterIndex, ExchangeSlotIndex)
  self:SetGemAutoEquip(true)
end

function s_WP_GD_GemSystem:OnTmpTeamGemDataChange(EventData)
  self:UpdateBagGemDataState()
end

function s_WP_GD_GemSystem:GetGemAutoEquip()
  return self.WantedPosterGameplayModule:IsGemAutoEquip()
end

function s_WP_GD_GemSystem:SetGemAutoEquip(bOff)
  local reqBody = {
    wanted_id = self.WantedPosterGameplayModule:GetWPEntryID(),
    off = bOff
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_GEM_AUTO_EQUIP_REQ, reqBody, false)
end

function s_WP_GD_GemSystem:recv_WP_GemAutoEquip(msg)
  if not msg then
    return
  end
  if 0 ~= msg.result then
    return
  end
  local bOff = msg.off
  self.WantedPosterGameplayModule:SetGemAutoEquip(bOff)
  self.Delegate_GemAutoEquipOff:Broadcast(bOff)
end

function s_WP_GD_GemSystem:_tryPlaceFallback(teamGemData, sortedMembers, gemLimit, gemId)
  for _, memberInfo in ipairs(sortedMembers) do
    local charIndex = memberInfo.charIndex
    local maxSlots = gemLimit[charIndex] or 0
    local freeSlot = self:_findFreeGemSlotIndex(teamGemData, charIndex, maxSlots)
    if freeSlot then
      if not teamGemData[charIndex] then
        teamGemData[charIndex] = {}
      end
      teamGemData[charIndex][freeSlot] = {
        GemID = gemId,
        GemState = _SP.MsgEnum.EnmGemState.EMPTY
      }
      return {heroIndex = charIndex, gemIndex = freeSlot}
    end
  end
  return nil
end

function s_WP_GD_GemSystem:_simulateSingleGem(teamGemData, sortedMembers, gemLimit, gemId)
  for _, memberInfo in ipairs(sortedMembers) do
    local charIndex = memberInfo.charIndex
    local maxSlots = gemLimit[charIndex] or 0
    local recommendCfg = memberInfo.recommendCfg
    if recommendCfg then
      local result = self:_tryPlaceByRecommendGem(teamGemData, charIndex, maxSlots, gemId, recommendCfg)
      if result then
        return {
          heroIndex = result.heroIndex,
          gemIndex = result.gemIndex
        }, result.replacedGemId
      end
      result = self:_tryPlaceByRecommendTag(teamGemData, charIndex, maxSlots, gemId, recommendCfg)
      if result then
        return {
          heroIndex = result.heroIndex,
          gemIndex = result.gemIndex
        }, result.replacedGemId
      end
    end
  end
  local fallbackResult = self:_tryPlaceFallback(teamGemData, sortedMembers, gemLimit, gemId)
  if fallbackResult then
    return fallbackResult, 0
  end
  return nil, 0
end

function s_WP_GD_GemSystem:_findGemInTeam(teamGemData, gemLimit, gemId)
  if not teamGemData then
    return nil
  end
  local charIndices = {}
  for charIndex in pairs(teamGemData) do
    table.insert(charIndices, charIndex)
  end
  table.sort(charIndices)
  for _, charIndex in ipairs(charIndices) do
    local charGemData = teamGemData[charIndex]
    local maxSlots = gemLimit[charIndex] or 0
    for slotIndex = 1, maxSlots do
      if charGemData[slotIndex] and charGemData[slotIndex].GemID == gemId then
        return {heroIndex = charIndex, gemIndex = slotIndex}
      end
    end
  end
  return nil
end

function s_WP_GD_GemSystem:GetGemEquipTargetCharacterIndex(gemId_1, bMerge)
  if not gemId_1 or 0 == gemId_1 then
    return 0, {}
  end
  local ConstTeamData = self.TeamDataSystem:GetCurrentTeamCharacterCharacterIDsConst()
  if not ConstTeamData then
    return 0, {}
  end
  local roomID = self.WantedPosterGameplayModule:GetWantedPosterTypeID()
  local wantedPosterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, roomID)
  if not wantedPosterConfig then
    return 0, {}
  end
  local gemLimit = wantedPosterConfig.GemLimit
  local wantedPosterID = self.WantedPosterGameplayModule:GetWPEntryID()
  local teamGemData = self.PlayerDetailDataModule:GetTeamGemDataConst_Tmp(wantedPosterID, _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED)
  if not teamGemData then
    return 0, {}
  end
  local rehearsalData = {}
  local selectIndex = 0
  local bManualEquip = self:GetGemAutoEquip()
  if bManualEquip then
    if bMerge then
      local gemTableData = self:GetGemTableData(gemId_1)
      if not gemTableData or not gemTableData.GemSource then
        return 0, {}
      end
      local srcGemId1 = gemTableData.GemSource[1]
      local srcGemId2 = gemTableData.GemSource[2]
      local existing1 = srcGemId1 and 0 ~= srcGemId1 and self:_findGemInTeam(teamGemData, gemLimit, srcGemId1) or nil
      local existing2 = srcGemId2 and 0 ~= srcGemId2 and self:_findGemInTeam(teamGemData, gemLimit, srcGemId2) or nil
      if existing1 and existing2 then
        if existing1.heroIndex == existing2.heroIndex then
          selectIndex = existing1.heroIndex
          table.insert(rehearsalData, {
            HeroIndex = existing1.heroIndex,
            GemIndex = math.max(existing1.gemIndex, existing2.gemIndex)
          })
        else
          selectIndex = math.min(existing1.heroIndex, existing2.heroIndex)
          table.insert(rehearsalData, {
            HeroIndex = existing1.heroIndex,
            GemIndex = existing1.gemIndex
          })
          table.insert(rehearsalData, {
            HeroIndex = existing2.heroIndex,
            GemIndex = existing2.gemIndex
          })
        end
      elseif existing1 then
        selectIndex = existing1.heroIndex
        table.insert(rehearsalData, {
          HeroIndex = existing1.heroIndex,
          GemIndex = existing1.gemIndex
        })
      elseif existing2 then
        selectIndex = existing2.heroIndex
        table.insert(rehearsalData, {
          HeroIndex = existing2.heroIndex,
          GemIndex = existing2.gemIndex
        })
      end
      return selectIndex, rehearsalData
    end
    local existing = self:_findGemInTeam(teamGemData, gemLimit, gemId_1)
    if existing then
      selectIndex = existing.heroIndex
      table.insert(rehearsalData, {
        HeroIndex = existing.heroIndex,
        GemIndex = existing.gemIndex
      })
    end
    return selectIndex, rehearsalData
  end
  if bMerge then
    local simData = {}
    _SP.DeepCopyTable(teamGemData, simData)
    local sortedMembers = self:_buildSortedMembersForEquip(ConstTeamData)
    local gem1Result
    if sortedMembers and #sortedMembers > 0 then
      local MAX_ITERATIONS = 32
      local pendingGems = {gemId_1}
      local iteration = 0
      while #pendingGems > 0 and MAX_ITERATIONS > iteration do
        local curGemId = table.remove(pendingGems, 1)
        iteration = iteration + 1
        local placeResult, replacedGemId = self:_simulateSingleGem(simData, sortedMembers, gemLimit, curGemId)
        if placeResult then
          if curGemId == gemId_1 then
            gem1Result = placeResult
          end
          if replacedGemId and replacedGemId > 0 then
            table.insert(pendingGems, replacedGemId)
          end
        end
      end
    end
    if not gem1Result then
      return 0, {}
    end
    local gemTableData = self:GetGemTableData(gemId_1)
    if not gemTableData or not gemTableData.GemSource then
      return 0, {}
    end
    local srcGemId1 = gemTableData.GemSource[1]
    local srcGemId2 = gemTableData.GemSource[2]
    local existing1 = srcGemId1 and 0 ~= srcGemId1 and self:_findGemInTeam(teamGemData, gemLimit, srcGemId1) or nil
    local existing2 = srcGemId2 and 0 ~= srcGemId2 and self:_findGemInTeam(teamGemData, gemLimit, srcGemId2) or nil
    if existing1 and existing2 then
      if existing1.heroIndex == existing2.heroIndex then
        selectIndex = existing1.heroIndex
        table.insert(rehearsalData, {
          HeroIndex = existing1.heroIndex,
          GemIndex = math.max(existing1.gemIndex, existing2.gemIndex)
        })
      else
        selectIndex = gem1Result.heroIndex
        table.insert(rehearsalData, {
          HeroIndex = existing1.heroIndex,
          GemIndex = existing1.gemIndex
        })
        table.insert(rehearsalData, {
          HeroIndex = existing2.heroIndex,
          GemIndex = existing2.gemIndex
        })
      end
    elseif existing1 then
      selectIndex = gem1Result.heroIndex
      table.insert(rehearsalData, {
        HeroIndex = existing1.heroIndex,
        GemIndex = existing1.gemIndex
      })
    elseif existing2 then
      selectIndex = gem1Result.heroIndex
      table.insert(rehearsalData, {
        HeroIndex = existing2.heroIndex,
        GemIndex = existing2.gemIndex
      })
    else
      selectIndex = gem1Result.heroIndex
      table.insert(rehearsalData, {
        HeroIndex = gem1Result.heroIndex,
        GemIndex = gem1Result.gemIndex
      })
    end
    return selectIndex, rehearsalData
  end
  local existing = self:_findGemInTeam(teamGemData, gemLimit, gemId_1)
  if existing then
    selectIndex = existing.heroIndex
    table.insert(rehearsalData, {
      HeroIndex = existing.heroIndex,
      GemIndex = existing.gemIndex
    })
    return selectIndex, rehearsalData
  end
  local simData = {}
  _SP.DeepCopyTable(teamGemData, simData)
  local sortedMembers = self:_buildSortedMembersForEquip(ConstTeamData)
  if not sortedMembers or 0 == #sortedMembers then
    return 0, {}
  end
  local MAX_ITERATIONS = 32
  local pendingGems = {gemId_1}
  local iteration = 0
  local gem1Result
  while #pendingGems > 0 and MAX_ITERATIONS > iteration do
    local curGemId = table.remove(pendingGems, 1)
    iteration = iteration + 1
    local placeResult, replacedGemId = self:_simulateSingleGem(simData, sortedMembers, gemLimit, curGemId)
    if placeResult then
      if curGemId == gemId_1 then
        gem1Result = placeResult
      end
      if replacedGemId and replacedGemId > 0 then
        table.insert(pendingGems, replacedGemId)
      end
    end
  end
  if gem1Result then
    selectIndex = gem1Result.heroIndex
    table.insert(rehearsalData, {
      HeroIndex = gem1Result.heroIndex,
      GemIndex = gem1Result.gemIndex
    })
  end
  return selectIndex, rehearsalData
end

function s_WP_GD_GemSystem:_getRecommendCfgFull(charaId, type)
  if not self._recommendCfgFullMap then
    self._recommendCfgFullMap = {}
    local dataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPGemRecommend)
    if dataTable then
      for _, row in pairs(dataTable) do
        if not self._recommendCfgFullMap[row.Character] then
          self._recommendCfgFullMap[row.Character] = {}
        end
        self._recommendCfgFullMap[row.Character][row.Type] = row
      end
    end
  end
  if self._recommendCfgFullMap[charaId] then
    return self._recommendCfgFullMap[charaId][type]
  end
  return nil
end

function s_WP_GD_GemSystem:_buildSortedMembersForEquip(ConstTeamData)
  local members = {}
  for charIndex, charaId in pairs(ConstTeamData) do
    if charaId and 0 ~= charaId then
      local type = 1 == charIndex and 1 or 0
      local recommendCfg = self:_getRecommendCfgFull(charaId, type)
      table.insert(members, {
        charIndex = charIndex,
        charaId = charaId,
        recommendCfg = recommendCfg
      })
    end
  end
  table.sort(members, function(a, b)
    local aIsMaster = 1 == a.charIndex
    local bIsMaster = 1 == b.charIndex
    if aIsMaster ~= bIsMaster then
      return aIsMaster
    end
    local aHasCfg = a.recommendCfg ~= nil
    local bHasCfg = b.recommendCfg ~= nil
    if aHasCfg ~= bHasCfg then
      return aHasCfg
    end
    if aHasCfg and bHasCfg then
      return (a.recommendCfg.Priority or 0) < (b.recommendCfg.Priority or 0)
    end
    return a.charIndex < b.charIndex
  end)
  return members
end

function s_WP_GD_GemSystem:_findFreeGemSlotIndex(teamGemData, charIndex, maxSlots)
  if not teamGemData or not teamGemData[charIndex] then
    if maxSlots > 0 then
      return 1
    end
    return nil
  end
  local charGemData = teamGemData[charIndex]
  for slotIndex = 1, maxSlots do
    if not charGemData[slotIndex] or 0 == charGemData[slotIndex].GemID then
      return slotIndex
    end
  end
  return nil
end

function s_WP_GD_GemSystem:_tryPlaceByRecommendGem(teamGemData, charIndex, maxSlots, gemId, recommendCfg)
  if not recommendCfg.RecommendGem then
    return nil
  end
  local newGemPos
  for i, recGemId in ipairs(recommendCfg.RecommendGem) do
    if recGemId == gemId then
      newGemPos = i
      break
    end
  end
  if not newGemPos then
    return nil
  end
  local freeSlot = self:_findFreeGemSlotIndex(teamGemData, charIndex, maxSlots)
  if freeSlot then
    if not teamGemData[charIndex] then
      teamGemData[charIndex] = {}
    end
    teamGemData[charIndex][freeSlot] = {
      GemID = gemId,
      GemState = _SP.MsgEnum.EnmGemState.EMPTY
    }
    return {
      heroIndex = charIndex,
      gemIndex = freeSlot,
      replacedGemId = 0
    }
  end
  if not teamGemData or not teamGemData[charIndex] then
    return nil
  end
  local charGemData = teamGemData[charIndex]
  local worstPos = -1
  local worstSlot = -1
  for slotIndex = 1, maxSlots do
    if charGemData[slotIndex] and 0 ~= charGemData[slotIndex].GemID then
      local equippedPos = 2147483647
      for j, recGemId in ipairs(recommendCfg.RecommendGem) do
        if recGemId == charGemData[slotIndex].GemID then
          equippedPos = j
          break
        end
      end
      if worstPos < equippedPos then
        worstPos = equippedPos
        worstSlot = slotIndex
      end
    end
  end
  if worstSlot > 0 and newGemPos < worstPos then
    local replacedGemId = charGemData[worstSlot].GemID
    charGemData[worstSlot].GemID = gemId
    return {
      heroIndex = charIndex,
      gemIndex = worstSlot,
      replacedGemId = replacedGemId
    }
  end
  return nil
end

function s_WP_GD_GemSystem:_tryPlaceByRecommendTag(teamGemData, charIndex, maxSlots, gemId, recommendCfg)
  if not recommendCfg.RecommendTag or 0 == #recommendCfg.RecommendTag then
    return nil
  end
  local gemCfg = self._gem_table[gemId]
  if not (gemCfg and gemCfg.GemTag) or 0 == #gemCfg.GemTag then
    return nil
  end
  local newScore = self:_calcGemTagScore(gemId, recommendCfg)
  if 0 == #newScore then
    return nil
  end
  local freeSlot = self:_findFreeGemSlotIndex(teamGemData, charIndex, maxSlots)
  if freeSlot then
    if not teamGemData[charIndex] then
      teamGemData[charIndex] = {}
    end
    teamGemData[charIndex][freeSlot] = {
      GemID = gemId,
      GemState = _SP.MsgEnum.EnmGemState.EMPTY
    }
    return {
      heroIndex = charIndex,
      gemIndex = freeSlot,
      replacedGemId = 0
    }
  end
  if not teamGemData or not teamGemData[charIndex] then
    return nil
  end
  local charGemData = teamGemData[charIndex]
  local worstScore
  local worstSlot = -1
  for slotIndex = 1, maxSlots do
    if charGemData[slotIndex] and 0 ~= charGemData[slotIndex].GemID then
      local score = self:_calcGemTagScore(charGemData[slotIndex].GemID, recommendCfg)
      if not worstScore or self:_tagScoreLess(score, worstScore) then
        worstScore = score
        worstSlot = slotIndex
      end
    end
  end
  if worstSlot > 0 and nil ~= worstScore and self:_tagScoreLess(worstScore, newScore) then
    local replacedGemId = charGemData[worstSlot].GemID
    charGemData[worstSlot].GemID = gemId
    return {
      heroIndex = charIndex,
      gemIndex = worstSlot,
      replacedGemId = replacedGemId
    }
  end
  return nil
end

function s_WP_GD_GemSystem:_calcGemTagScore(gemId, recommendCfg)
  local gemCfg = self._gem_table[gemId]
  if not gemCfg or not gemCfg.GemTag then
    return {}
  end
  local matchedPositions = {}
  for i, rTag in ipairs(recommendCfg.RecommendTag) do
    for _, gTag in ipairs(gemCfg.GemTag) do
      if gTag == rTag then
        table.insert(matchedPositions, i)
        break
      end
    end
  end
  return matchedPositions
end

function s_WP_GD_GemSystem:_tagScoreLess(a, b)
  if #a ~= #b then
    return #a < #b
  end
  for i = 1, #a do
    if a[i] ~= b[i] then
      return a[i] > b[i]
    end
  end
  return false
end

function s_WP_GD_GemSystem:IsInWantedPosterModule()
  return self.MainModuleConfig.ModuleType == _SP.CommonDefine.ModuleType.WantedPoster
end

return s_WP_GD_GemSystem

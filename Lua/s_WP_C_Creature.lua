local s_WP_C_Creature = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_C_Creature:OnConstruct()
  self.CreatureList = {}
  self.OnCreatureListUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OpenSelectionUIDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.CloseSelectionUIDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.OpenObtainUIDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.CloseObtainUIDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.bCreatureListInitialized = true
  self.CreatureListInitializedDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.CreatureReqHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_BIONICS_RES.cmd, self, self.OnCreatureRsp)
  self.CreatureNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_BIONICS_NTF.cmd, self, self.OnCreatureNtf)
  self.ChooseAwardRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_CHOOSE_AWARD.cmd, self, self.OnChooseAwardRsp)
  self.GiveUpCreatureHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_BIONIC_GIVEUP_RSP.cmd, self, self.OnDropCreatureRsp)
  self:InitCreatureMaxCount()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisConnectedEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnected)
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_WP_C_Creature:OnInitializeNetworkData()
  if _SP.NetWork:IsNetMode() then
    self.bCreatureListInitialized = false
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_BIONICS_REQ, {}, false)
  end
end

function s_WP_C_Creature:OnDisConnected()
  _SP.Logger.Log("s_WP_C_Creature:OnDisConnected")
  self:CloseWPCreatureObtainUI(2)
end

function s_WP_C_Creature:OnEstablish()
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WantedPosterGameplayModule and WantedPosterGameplayModule:HasSettlementFinished() == true then
    _SP.Logger.Log("s_WP_C_Creature:OnEstablish: WantedPosterGameplay settlement finished, return.")
    return
  end
  if _SP.NetWork:IsNetMode() then
    self.bCreatureListInitialized = false
    _SP.Logger.Log("s_WP_C_Creature:OnEstablish")
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_BIONICS_REQ, {}, false)
  end
end

function s_WP_C_Creature:OnInitialize()
  local OutsideAttribute = self:GetOtherSubModule("OutsideAttribute")
  if nil ~= OutsideAttribute then
    self.WantedSilverCreatureOutsideAttribute = OutsideAttribute:GetSubModuleSystem("WantedSilverCreatureOutsideAttribute")
  else
    _SP.Logger.LogError("s_WP_C_Creature:OnConstruct: OutsideAttribute module not found !")
  end
end

function s_WP_C_Creature:OnActive()
  if self.ObtainParam ~= nil then
    self:DispatchWPCreatureObtainUI(self.ObtainParam)
    self.ObtainParam = nil
  end
end

function s_WP_C_Creature:OnUnInitialize()
  self.CreatureList = nil
  self.CreatureAwardInfo = nil
  self.ObtainParam = nil
  self.OpenSelectionUIDelegate:UnBind()
  self.CloseSelectionUIDelegate:UnBind()
  self.OpenObtainUIDelegate:UnBind()
  self.CloseObtainUIDelegate:UnBind()
  self.CreatureListInitializedDelegate:UnBind()
  if self.CreatureReqHandle then
    _SP.NetWork:UnRegisterNetHandler(self.CreatureReqHandle)
    self.CreatureReqHandle = nil
  end
  if self.CreatureNtfHandle then
    _SP.NetWork:UnRegisterNetHandler(self.CreatureNtfHandle)
    self.CreatureNtfHandle = nil
  end
  if self.ChooseAwardRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ChooseAwardRspHandle)
    self.ChooseAwardRspHandle = nil
  end
  if self.GiveUpCreatureHandle then
    _SP.NetWork:UnRegisterNetHandler(self.GiveUpCreatureHandle)
    self.GiveUpCreatureHandle = nil
  end
  _SP.NetWork:UnRegisterNetHandler(self.NetDisConnectedEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
end

function s_WP_C_Creature:InitCreatureMaxCount()
  self.CreatureMaxCount = 4
  local RawWantedPosterConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterConfig)
  if not RawWantedPosterConfig then
    _SP.Logger.LogCfgError("P_WantedPosterConfig", nil, nil, "s_WP_C_Creature:InitCreatureMaxCount P_WantedPosterConfig not found")
    return
  end
  if not RawWantedPosterConfig.CreatureMaxCount then
    _SP.Logger.LogError("s_WP_C_Creature:InitCreatureMaxCount Key:CreatureMaxCount not found in P_WantedPosterConfig")
    return
  end
  self.CreatureMaxCount = tonumber(RawWantedPosterConfig.CreatureMaxCount)
end

function s_WP_C_Creature:OnCreatureRsp(MsgInfo)
  self.bCreatureListInitialized = true
  _SP.Logger.Log("s_WP_C_Creature:CreatureRsp")
  if 0 == MsgInfo.result then
    local ServerCreatureList = self:ParseWPCreatureMsg(MsgInfo)
    if next(ServerCreatureList) == nil then
      return
    end
    local Count = 0
    local MinIndex = math.min(self.CreatureMaxCount, _SP.SPUtil.CountTableNum(ServerCreatureList))
    for _, Creature in pairs(ServerCreatureList) do
      Count = Count + 1
      if MinIndex < Count then
        break
      end
      local TempCreature = {
        CreatureUniqID = Creature.CreatureUniqID,
        CreatureID = Creature.CreatureID,
        Priority = Count
      }
      self.CreatureList[TempCreature.CreatureUniqID] = TempCreature
    end
    self:UpdateCreatureListFromServer(ServerCreatureList)
  else
    _SP.Logger.LogWarn("s_WP_C_Creature:CreatureRsp, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
  end
  self.CreatureListInitializedDelegate:ExecuteIfBind()
end

function s_WP_C_Creature:OnCreatureNtf(MsgInfo)
  _SP.Logger.Log("s_WP_C_Creature:OnCreatureNtf")
  local InCreatureList = self:ParseWPCreatureMsg(MsgInfo)
  local NotShowObtainUI = MsgInfo.type == _SP.DataManager.DataEnumTypeConfig.EWantedAwardType.AddCreatureSelect
  self:UpdateCreatureListFromServer(InCreatureList, NotShowObtainUI)
end

function s_WP_C_Creature:UpdateCreatureListFromServer(InCreatureList, NotShowObtainUI)
  local DiffResult = self:_DiffCreature(self.CreatureList, InCreatureList)
  local ObtainParamList = {}
  local AfterModList = _SP.SPUtil.clone(self.CreatureList, false)
  for _, v in pairs(DiffResult.ToReplace or {}) do
    AfterModList[v.CreatureUniqID] = {
      CreatureUniqID = v.CreatureUniqID,
      CreatureID = v.CreatureID,
      Priority = AfterModList[v.ReplacedUniqID].Priority
    }
    AfterModList[v.ReplacedUniqID] = nil
  end
  for _, v in pairs(DiffResult.ToUpgrade or {}) do
    local TempSnapshot = _SP.SPUtil.clone(AfterModList, false)
    local ObtainParam = {CurCreatureList = TempSnapshot, NewCreature = v}
    table.insert(ObtainParamList, ObtainParam)
    AfterModList[v.CreatureUniqID] = {
      CreatureUniqID = v.CreatureUniqID,
      CreatureID = v.CreatureID,
      Priority = AfterModList[v.UpgradedUniqID].Priority
    }
    AfterModList[v.UpgradedUniqID] = nil
  end
  for _, v in pairs(DiffResult.ToAdd or {}) do
    local TempSnapshot = _SP.SPUtil.clone(AfterModList, false)
    local ObtainParam = {CurCreatureList = TempSnapshot, NewCreature = v}
    table.insert(ObtainParamList, ObtainParam)
    AfterModList[v.CreatureUniqID] = {
      CreatureUniqID = v.CreatureUniqID,
      CreatureID = v.CreatureID,
      Priority = _SP.SPUtil.CountTableNum(AfterModList) + 1
    }
  end
  if nil ~= next(DiffResult.OverCapacity) then
    local ObtainParam = {
      CurCreatureList = AfterModList,
      NewCreature = DiffResult.OverCapacity[1]
    }
    table.insert(ObtainParamList, ObtainParam)
  end
  if true ~= NotShowObtainUI and nil ~= next(ObtainParamList) then
    self:DispatchWPCreatureObtainUI(ObtainParamList)
  end
  self:UpdateCreatureList(AfterModList)
end

function s_WP_C_Creature:UpdateCreatureList(InCreatureList)
  _SP.Logger.Log("s_WP_C_Creature:UpdateCreatureList")
  if nil == InCreatureList then
    _SP.Logger.LogWarn("s_WP_C_Creature:UpdateCreatureList InCreatureList is nil")
    self.CreatureList = {}
    return
  end
  local ServerCreatureUniqIDList = {}
  local IsUpdated = false
  for _, v in pairs(InCreatureList) do
    ServerCreatureUniqIDList[v.CreatureUniqID] = true
    if not self.CreatureList[v.CreatureUniqID] then
      self.CreatureList[v.CreatureUniqID] = {
        CreatureUniqID = v.CreatureUniqID,
        CreatureID = v.CreatureID,
        Priority = v.Priority
      }
      IsUpdated = true
      if nil ~= self.WantedSilverCreatureOutsideAttribute then
        self.WantedSilverCreatureOutsideAttribute:FillFixedAttributeData(v.CreatureUniqID, self.ParentSubModule:GetSilverCreatureID(v.CreatureUniqID))
      end
    end
  end
  for k, _ in pairs(self.CreatureList) do
    if true ~= ServerCreatureUniqIDList[k] then
      self.CreatureList[k] = nil
      IsUpdated = true
      if nil ~= self.WantedSilverCreatureOutsideAttribute then
        self.WantedSilverCreatureOutsideAttribute:RemoveAttributeContainer(k)
      end
    end
  end
  if IsUpdated then
    self.OnCreatureListUpdateDelegate:Broadcast(self.CreatureList)
  end
end

function s_WP_C_Creature:DispatchWPCreatureSelection(InCreatureAwardInfo)
  if nil == InCreatureAwardInfo then
    _SP.Logger.LogWarn("s_WP_C_Creature:DispatchWPCreatureSelectionUI Param is nil")
    return
  end
  self.CreatureAwardInfo = {}
  local formatCreatureInfo = _SP.SPUtil.clone(InCreatureAwardInfo, false)
  for _, AwardInfo in pairs(formatCreatureInfo) do
    AwardInfo.CreatureInfoList = {}
    for i = 1, 3 do
      local Creature = {
        CreatureID = AwardInfo.AwardIDList[i],
        CreatureUpgradeID = AwardInfo.AwardIDList[i + 3]
      }
      table.insert(AwardInfo.CreatureInfoList, Creature)
    end
    self.CreatureAwardInfo[AwardInfo.ID] = AwardInfo
  end
  if nil ~= formatCreatureInfo[1] then
    self.OpenSelectionUIDelegate:ExecuteIfBind(formatCreatureInfo[1])
  else
    _SP.Logger.LogError("s_WP_C_Creature:DispatchWPCreatureSelection formatCreatureInfo")
  end
end

function s_WP_C_Creature:CloseWPCreatureSelectionUI(Reason, finish)
  if nil == Reason then
    _SP.Logger.LogWarn("s_WP_C_Creature:CloseWPCreatureSelectionUI No reason received")
    self.CloseSelectionUIDelegate:ExecuteIfBind(Reason)
    return
  end
  _SP.Logger.LogFormat("s_WP_C_Creature:CloseWPCreatureSelectionUI, Reason=%q---0 UI\229\133\179\233\151\173 1 \233\128\137\230\139\169\230\136\144\229\138\159 2 \233\148\153\232\175\175", Reason)
  self.CloseSelectionUIDelegate:ExecuteIfBind(Reason, finish)
end

function s_WP_C_Creature:DispatchWPCreatureObtainUI(CreatureInfo)
  if nil == CreatureInfo or nil == next(CreatureInfo) then
    _SP.Logger.LogWarn("s_WP_C_Creature:OpenWPCreatureObtainUI Param is invalid")
    return
  end
  if self.OpenObtainUIDelegate:IsBinded() == false then
    self.ObtainParam = CreatureInfo
  end
  self.OpenObtainUIDelegate:ExecuteIfBind(CreatureInfo)
end

function s_WP_C_Creature:CloseWPCreatureObtainUI(Reason)
  if nil == Reason then
    _SP.Logger.LogWarn("s_WP_C_Creature:CloseWPCreatureObtainUI No reason received")
    self.CloseObtainUIDelegate:ExecuteIfBind(Reason)
    return
  end
  _SP.Logger.LogFormat("s_WP_C_Creature:CloseWPCreatureObtainUI, Reason=%q --- 0 UI\229\133\179\233\151\173 1 \229\136\160\233\153\164\230\136\144\229\138\159 2 \233\148\153\232\175\175", Reason)
  self.CloseObtainUIDelegate:ExecuteIfBind(Reason)
end

function s_WP_C_Creature:GetWPCreatureAffix(CreatureUniqID)
  if self.CreatureList == nil or self.CreatureList[CreatureUniqID] == nil then
    _SP.Logger.LogWarn("s_WP_C_Creature:GetWPCreatureAffix CreatureUniqID not found")
    return
  end
  local WantedPosterBattleEffectModule = self:GetOtherSubModule("WantedPosterBattleEffect")
  if not WantedPosterBattleEffectModule then
    _SP.Logger.LogWarn("s_WP_C_Creature:GetWPCreatureAffix WantedPosterBattleEffect not found")
    return
  end
  local BlessingModule = self:GetOtherSubModule("Blessing")
  if not BlessingModule then
    _SP.Logger.LogWarn("s_WP_C_Creature:GetWPCreatureAffix BlessingModule not found")
    return
  end
  local AffixAssembled = {}
  local InitialAffix = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterCreatureTable, self.CreatureList[CreatureUniqID].CreatureID)
  if InitialAffix and InitialAffix.AffixIDList then
    for _, v in pairs(InitialAffix.AffixIDList) do
      table.insert(AffixAssembled, v)
    end
  end
  local SilverCreatureID = self.ParentSubModule:GetSilverCreatureID(CreatureUniqID)
  local AffixMap = WantedPosterBattleEffectModule:GetWPBattleEffectAffix({SilverCreatureID})
  if AffixMap and AffixMap[SilverCreatureID] then
    for _, v in pairs(AffixMap[SilverCreatureID]) do
      table.insert(AffixAssembled, v)
    end
  end
  return AffixAssembled
end

function s_WP_C_Creature:ChooseCreature(StepAwardID, CreatureID, ReplacedCreatureUniqID)
  _SP.Logger.LogFormat("s_WP_C_Creature:ChooseCreature ChoosedCreatureID:%q, ReplacedCreatureUniqID:%q", CreatureID, ReplacedCreatureUniqID)
  self.StepAwardID = StepAwardID
  if self.StepAwardID == nil then
    _SP.Logger.LogWarn("s_WP_C_Creature:ChooseCreature self.StepAwardID is nil")
    return
  end
  if nil == CreatureID then
    _SP.Logger.LogWarn("s_WP_C_Creature:ChooseCreature Selected CreatureID is nil")
    return
  end
  local ChooseRequestBody = {
    step_award_id = self.StepAwardID,
    award = CreatureID,
    replaced_bionics_uniqid = ReplacedCreatureUniqID
  }
  _SP.Logger.LogFormat("s_WP_C_Creature:ChooseCreature, step_award_id=%q, award=%q, replaced_bionics_uniqid=%q", ChooseRequestBody.step_award_id, ChooseRequestBody.award, ChooseRequestBody.replaced_bionics_uniqid)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_CHOOSE_AWARD, ChooseRequestBody, true)
end

function s_WP_C_Creature:OnChooseAwardRsp(MsgInfo)
  _SP.Logger.LogFormat("s_WP_C_Creature:OnChooseCreatureRsp, self.StepAwardID=%q, step_award_id=%q", self.StepAwardID, MsgInfo.step_award_id)
  if self.StepAwardID ~= nil and MsgInfo.step_award_id == self.StepAwardID then
    if 0 == MsgInfo.result then
      self:CloseWPCreatureSelectionUI(1, MsgInfo.finish)
      _SP.Logger.Log("s_WP_C_Creature:OnChooseCreatureRsp choose success!")
    else
      self:CloseWPCreatureSelectionUI(2, MsgInfo.finish)
      _SP.Logger.LogWarn("s_WP_C_Creature:OnChooseCreatureRsp, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    end
  end
end

function s_WP_C_Creature:DropCreature(DropCreatureUniqID)
  if nil == DropCreatureUniqID then
    _SP.Logger.LogWarn("s_WP_C_Creature:DropCreature CreatureID is nil")
    return
  end
  local DropRequestBody = {bionics_uniqid = DropCreatureUniqID}
  _SP.Logger.LogFormat("s_WP_C_Creature:DropCreature, bionics_uniqid=%q", DropRequestBody.bionics_uniqid)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_BIONIC_GIVEUP_REQ, DropRequestBody, true)
end

function s_WP_C_Creature:OnDropCreatureRsp(MsgInfo)
  if 0 == MsgInfo.result then
    _SP.Logger.Log("s_WP_C_Creature:OnDropCreatureRsp drop success!")
    self:CloseWPCreatureObtainUI(1)
  else
    _SP.Logger.LogWarn("s_WP_C_Creature:OnDropCreatureRsp result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self:CloseWPCreatureObtainUI(2)
  end
end

function s_WP_C_Creature:ParseWPCreatureMsg(MsgInfo)
  if nil == MsgInfo or nil == MsgInfo.bionics then
    _SP.Logger.LogWarn("s_WP_C_Creature:ParseWPCreatureMsg MsgInfo is nil")
    return {}
  end
  local ParsedCreatureList = {}
  for _, v in pairs(MsgInfo.bionics) do
    ParsedCreatureList[v.uniq_id] = {
      CreatureUniqID = v.uniq_id,
      CreatureID = v.bionics_id,
      UpgradedUniqID = v.leveluped_uniq_id,
      ReplacedUniqID = v.replaced_uniq_id
    }
  end
  return ParsedCreatureList
end

function s_WP_C_Creature:_DiffCreature(InOldCreatureList, InNewCreatureList)
  local DiffResult = {
    ToAdd = {},
    ToDelete = {},
    ToUpgrade = {},
    ToReplace = {},
    OverCapacity = {}
  }
  for _, Creature in pairs(InNewCreatureList or {}) do
    if not InOldCreatureList or not InOldCreatureList[Creature.CreatureUniqID] then
      DiffResult.ToAdd[Creature.CreatureUniqID] = Creature
    end
  end
  for _, Creature in pairs(InOldCreatureList or {}) do
    if not InNewCreatureList or not InNewCreatureList[Creature.CreatureUniqID] then
      DiffResult.ToDelete[Creature.CreatureUniqID] = Creature
    end
  end
  for _, v in pairs(DiffResult.ToAdd) do
    if v.UpgradedUniqID ~= nil and DiffResult.ToDelete[v.UpgradedUniqID] ~= nil then
      DiffResult.ToUpgrade[v.CreatureUniqID] = v
      DiffResult.ToAdd[v.CreatureUniqID] = nil
      DiffResult.ToDelete[v.UpgradedUniqID] = nil
    end
  end
  for _, v in pairs(DiffResult.ToAdd) do
    if nil ~= v.ReplacedUniqID and nil ~= DiffResult.ToDelete[v.ReplacedUniqID] then
      DiffResult.ToReplace[v.CreatureUniqID] = v
      DiffResult.ToAdd[v.CreatureUniqID] = nil
      DiffResult.ToDelete[v.ReplacedUniqID] = nil
    end
  end
  local Count = _SP.SPUtil.CountTableNum(InNewCreatureList) - self.CreatureMaxCount
  if Count > 0 then
    for k, v in pairs(DiffResult.ToAdd) do
      Count = Count - 1
      if Count < 0 then
        break
      end
      table.insert(DiffResult.OverCapacity, v)
      DiffResult.ToAdd[k] = nil
    end
  end
  return DiffResult
end

return s_WP_C_Creature

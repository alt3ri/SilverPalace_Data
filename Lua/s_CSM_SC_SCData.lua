local s_CSM_SC_SCData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ENABLE_DETAIL_LOG = true

local function LogDetail(msg)
  if ENABLE_DETAIL_LOG then
    _SP.Logger.Log("[s_CSM_SC_SCData] " .. msg)
  end
end

local function LogDetailFormat(format, ...)
  if ENABLE_DETAIL_LOG then
    _SP.Logger.Log(string.format("[s_CSM_SC_SCData] " .. format, ...))
  end
end

function s_CSM_SC_SCData:RegisterOnSCDataChange(luaobject, callback, ...)
  self.OnSCDataChangedDelegate:Register(luaobject, callback, ...)
end

function s_CSM_SC_SCData:UnRegisterOnSCDataChange(bind_id)
  self.OnSCDataChangedDelegate:UnRegister(bind_id)
end

function s_CSM_SC_SCData:RegisterOnAcquireNewSC(luaobject, callback, ...)
  self.OnAcquireNewSCDelegate:Register(luaobject, callback, ...)
end

function s_CSM_SC_SCData:UnRegisterOnAcquireNewSC(bind_id)
  self.OnAcquireNewSCDelegate:UnRegister(bind_id)
end

function s_CSM_SC_SCData:RegisterOnSCCombined(luaobject, callback, ...)
  self.OnSCCombinedDelegate:Register(luaobject, callback, ...)
end

function s_CSM_SC_SCData:UnRegisterOnSCCombined(bind_id)
  self.OnSCCombinedDelegate:UnRegister(bind_id)
end

function s_CSM_SC_SCData:RegisterOnSCCollectFail(luaobject, callback, ...)
  self.OnSCCollectFailDelegate:Register(luaobject, callback, ...)
end

function s_CSM_SC_SCData:UnRegisterOnSCCollectFail(bind_id)
  self.OnSCCollectFailDelegate:UnRegister(bind_id)
end

function s_CSM_SC_SCData:RegisterOnSCBattleIDCahanged(luaobject, callback, ...)
  if self.OnSCDataBattleIDChangedDelegate then
    return self.OnSCDataBattleIDChangedDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_CSM_SC_SCData:UnRegisterOnSCBattleIDCahanged(bind_id)
  if self.OnSCDataBattleIDChangedDelegate then
    self.OnSCDataBattleIDChangedDelegate:UnRegister(bind_id)
  end
end

function s_CSM_SC_SCData:RegisterOnSCLeaveBattleIDCahanged(luaobject, callback, ...)
  if self.OnSCDataLeaveBattleIDChangedDelegate then
    return self.OnSCDataLeaveBattleIDChangedDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_CSM_SC_SCData:UnRegisterOnSCLeaveBattleIDCahanged(bind_id)
  if self.OnSCDataLeaveBattleIDChangedDelegate then
    self.OnSCDataLeaveBattleIDChangedDelegate:UnRegister(bind_id)
  end
end

function s_CSM_SC_SCData:GetSCNextUpgradeItemID(item_id)
  if self.ItemCombineTable == nil then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCNextUpgradeItemID: ItemCombineTable is nil.")
    return nil
  end
  if self.ItemCombineTable[item_id] == nil then
    return nil
  end
  return self.ItemCombineTable[item_id].DstItemID
end

function s_CSM_SC_SCData:GetSCList()
  LogDetailFormat("GetSCList - \232\142\183\229\143\150\230\182\178\233\147\182\231\148\159\231\137\169\229\136\151\232\161\168, BattleCreatureID=%d", self.BattleCreatureID)
  local BattleList = {}
  local OtherList = {}
  local Alltab = self.SCDataContainer:GetAllSCData()
  LogDetailFormat("\230\128\187\230\182\178\233\147\182\231\148\159\231\137\169\230\149\176\233\135\143: %d", #Alltab)
  for _, Data in pairs(Alltab) do
    if Data.bind_id == self.BattleCreatureID then
      table.insert(BattleList, Data)
    else
      table.insert(OtherList, Data)
    end
  end
  table.sort(OtherList, function(a, b)
    if a.quality ~= b.quality then
      return a.quality > b.quality
    elseif a.level ~= b.level then
      return a.level > b.level
    else
      return a.item_id > b.item_id
    end
  end)
  for _, v in ipairs(OtherList) do
    table.insert(BattleList, v)
  end
  for _, Data in pairs(BattleList) do
    Data.level = self:GetSCDataRealLv(Data.bind_id)
  end
  LogDetailFormat("GetSCList\229\174\140\230\136\144 - \232\191\148\229\155\158\229\136\151\232\161\168\230\149\176\233\135\143: %d (\229\135\186\230\136\152:%d, \229\133\182\228\187\150:%d)", #BattleList, #BattleList - #OtherList, #OtherList)
  return BattleList
end

function s_CSM_SC_SCData:CombineSC(bind_id1, bind_id2)
  LogDetailFormat("CombineSC - \232\175\183\230\177\130\229\144\136\230\136\144\230\182\178\233\147\182\231\148\159\231\137\169: bind_id1=%d, bind_id2=%d", bind_id1, bind_id2)
  if _SP.NetWork:IsNetMode() then
    self.SelectedSCBindID = bind_id1
    local reqBody = {
      uniq_id = {bind_id1, bind_id2}
    }
    _SP.Logger.LogFormat("SubModule_SilverCreature.s_CSM_SC_SCData:CombineSC: bind_id1: %q, bind_id2: %q", bind_id1, bind_id2)
    LogDetail("\229\144\136\230\136\144\232\175\183\230\177\130\229\183\178\229\143\145\233\128\129")
  else
    LogDetail("\233\157\158\231\189\145\231\187\156\230\168\161\229\188\143\239\188\140\232\183\179\232\191\135\229\144\136\230\136\144\232\175\183\230\177\130")
  end
end

function s_CSM_SC_SCData:ReleaseSC(bind_id)
  LogDetailFormat("ReleaseSC - \232\175\183\230\177\130\233\135\138\230\148\190\230\182\178\233\147\182\231\148\159\231\137\169: bind_id\231\177\187\229\158\139=%s", type(bind_id))
  if _SP.NetWork:IsNetMode() then
    local reqBody = {}
    if type(bind_id) == "number" then
      reqBody.uniq_id = {bind_id}
      LogDetailFormat("\233\135\138\230\148\190\229\141\149\228\184\170\230\182\178\233\147\182\231\148\159\231\137\169: bind_id=%d", bind_id)
      _SP.Logger.LogFormat("SubModule_SilverCreature.s_CSM_SC_SCData:ReleaseSC: bind_id: %q", bind_id)
    elseif type(bind_id) == "table" then
      reqBody.uniq_id = bind_id
      LogDetailFormat("\230\137\185\233\135\143\233\135\138\230\148\190\230\182\178\233\147\182\231\148\159\231\137\169: \230\149\176\233\135\143=%d", #bind_id)
      for _, v in ipairs(bind_id) do
        _SP.Logger.LogFormat("SubModule_SilverCreature.s_CSM_SC_SCData:ReleaseSC: bind_id: %q", v)
      end
    else
      _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:ReleaseSC: invalid bind_id type: %q", type(bind_id))
      return
    end
    LogDetail("\229\143\145\233\128\129\233\135\138\230\148\190\232\175\183\230\177\130")
  else
    LogDetail("\230\156\172\229\156\176\230\168\161\229\188\143\239\188\140\231\155\180\230\142\165\231\167\187\233\153\164\230\149\176\230\141\174")
    self.SCDataContainer:RemoveData(bind_id)
    self.OnSCDataChangedDelegate:Broadcast()
  end
end

function s_CSM_SC_SCData:GetSCDataByBindID(bind_id)
  if self.SCDataContainer[bind_id] == nil then
    return nil
  end
  return _SP.CopyTable(self.SCDataContainer[bind_id], {})
end

function s_CSM_SC_SCData:GetSCCombinePreview(bind_id1, bind_id2)
  local SCData1 = self.SCDataContainer[bind_id1]
  local SCData2 = self.SCDataContainer[bind_id2]
  if nil == SCData1 or nil == SCData2 then
    _SP.Logger.Log("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCCombinePreview: can not find silverCreature with BindID: %q or %q", bind_id1, bind_id2)
    return nil, nil
  end
  if SCData1.item_id ~= SCData2.item_id then
    _SP.Logger.Log("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCCombinePreview: can not combine silverCreature with different itemID: %q and %q", SCData1.item_id, SCData2.item_id)
    return nil, nil
  end
  for SrcItemID, v in pairs(self.ItemCombineTable) do
    if SrcItemID == SCData1.item_id then
      local targetItemData = self.ItemTable[v.DstItemID]
      if nil ~= targetItemData then
        local SCData = self.SCGrowthTable[tonumber(targetItemData.Param[1])]
        if nil ~= SCData then
          local SCDataPreview = {
            ID = SCData.ID,
            level = math.max(SCData1.level, SCData2.level),
            quality = targetItemData.Rare,
            cost = SCData.Cost,
            summonedID = SCData.SummonedID
          }
          return SCDataPreview, self:GetSCShowAttributes(SCData.ID, SCDataPreview.level, SCDataPreview.quality)
        else
          _SP.Logger.Log("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCCombinePreview: can not find silverCreature with ID: %q", targetItemData.Param[1])
          return nil, nil
        end
      end
    end
  end
end

function s_CSM_SC_SCData:GetSCShowAttributes(SCID, level, quality)
  local SCAttributes = self:GetSCAttributes(SCID, level, quality)
  if nil == SCAttributes then
    return {}
  end
  return self:ConvertRawAttributeToShowAttribute(SCAttributes)
end

function s_CSM_SC_SCData:ConvertRawAttributeToShowAttribute(rawAttribute)
  local OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  if nil == OutsideAttributeModule then
    return {}
  end
  local C_OutsideAttributeDisplayTable = OutsideAttributeModule:GetAttributeDisplayTable()
  if nil == C_OutsideAttributeDisplayTable then
    return {}
  end
  local entry_details_table = OutsideAttributeModule:GetAttributeDisplayEntryDetailsTable(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.SilverCreatureTotal)
  if nil == entry_details_table then
    return {}
  end
  local AttributeShowList = {}
  for k, v in pairs(entry_details_table) do
    local attr_enum = OutsideAttributeModule:GetAttributeEnum(v.Attribute)
    local attr_info = rawAttribute[attr_enum]
    if nil ~= attr_info then
      local display_cfg = OutsideAttributeModule:GetAttributeDisplayConfigByName(v.Attribute)
      if nil ~= display_cfg then
        local attributeInfo = {}
        attributeInfo.ID = k
        attributeInfo.ShowName = _SP.MultiLanguageManager:GetLanguageTransData(display_cfg.Name)
        attributeInfo.Icon = display_cfg.Icon
        attributeInfo.Order = v.Order
        if attr_info.Allow_Permyriad then
          local value = 0
          value = attr_info.Value
          value = value / 10000 * 100
          value = string.format("%.2f%%", value)
          attributeInfo.Value = value
        else
          attributeInfo.Value = math.floor(attr_info.Value)
        end
        table.insert(AttributeShowList, attributeInfo)
      end
    end
  end
  _SP.SPUtil.SortByField(AttributeShowList, "Order", true)
  for k, v in pairs(AttributeShowList) do
    v.Order = nil
  end
  return AttributeShowList
end

function s_CSM_SC_SCData:GetSCShowAttributesByBindID(bindID)
  local SCAttributeList = self:GetSCAttributesByBindID(bindID)
  if not SCAttributeList then
    _SP.Logger.Log("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCShowAttributesByBindID: can not find silverCreature with BindID: %q", bindID)
    return {}
  end
  return self:ConvertRawAttributeToShowAttribute(SCAttributeList)
end

function s_CSM_SC_SCData:GetSCAttributesByBindID(bindID)
  if self.SCDataContainer[bindID] == nil then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCAttributesByID: can not find silverCreature with BindID: %q", bindID)
    return nil
  end
  local OwnedSCData = self.SCDataContainer[bindID]
  local TargetSCGrowthData = self.SCGrowthTable[OwnedSCData.ID]
  if nil == TargetSCGrowthData then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCAttributesByID: can not find silverCreatureGrowthData with silverCreatureID: %q", OwnedSCData.ID)
    return nil
  end
  local curWorldLV = _SP.NetWork:GetWorldLevelCur() - 1
  local RealLevel = TargetSCGrowthData.Level + curWorldLV * TargetSCGrowthData.WorldLevelCoef
  local Quality = OwnedSCData.quality
  return self:GetSCAttributes(OwnedSCData.ID, RealLevel, Quality)
end

function s_CSM_SC_SCData:GetSCDataRealLv(bindID)
  if self.SCDataContainer[bindID] == nil then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCAttributesByID: can not find silverCreature with BindID: %q", bindID)
    return nil
  end
  local OwnedSCData = self.SCDataContainer[bindID]
  local TargetSCGrowthData = self.SCGrowthTable[OwnedSCData.ID]
  if nil == TargetSCGrowthData then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCAttributesByID: can not find silverCreatureGrowthData with silverCreatureID: %q", OwnedSCData.ID)
    return nil
  end
  local curWorldLV = _SP.NetWork:GetWorldLevelCur() - 1
  local RealLevel = TargetSCGrowthData.Level + curWorldLV * TargetSCGrowthData.WorldLevelCoef
  return RealLevel
end

function s_CSM_SC_SCData:GetSClevel(bindID)
  if self.SCDataContainer[bindID] == nil then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCAttributesByID: can not find silverCreature with BindID: %q", bindID)
    return nil
  end
  local OwnedSCData = self.SCDataContainer[bindID]
  local curWorldLV = _SP.NetWork:GetWorldLevelCur() - 1
  local TargetSCGrowthData = self.SCGrowthTable[OwnedSCData.ID]
  if nil == TargetSCGrowthData then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCAttributesByID: can not find silverCreatureGrowthData with silverCreatureID: %q", OwnedSCData.ID)
    return nil
  end
  return TargetSCGrowthData.Level
end

local SCDataContainer = {}

function SCDataContainer:new()
  local instance = setmetatable({
    SCList = {}
  }, SCDataContainer)
  return instance
end

function SCDataContainer:__newindex(key, value)
  _SP.Logger.Log("This is a protected meta table function, use Initialize(teamList) instead.")
end

function SCDataContainer:__index(key)
  if type(key) == "number" then
    return self.SCList[key]
  end
  return SCDataContainer[key]
end

function SCDataContainer:AddData(SCData)
  self.SCList[SCData.bind_id] = SCData
end

function SCDataContainer:RemoveData(bind_id)
  self.SCList[bind_id] = nil
end

function SCDataContainer:GetAllSCData()
  local RetTb = {}
  for _, Data in pairs(self.SCList) do
    RetTb[#RetTb + 1] = Data
  end
  _SP.SPUtil.SortByField(RetTb, "order_id", true)
  return RetTb
end

function s_CSM_SC_SCData:OnConstruct(waitingList)
  LogDetail("OnConstruct - \229\188\128\229\167\139\230\158\132\233\128\160\230\182\178\233\147\182\231\148\159\231\137\169\230\149\176\230\141\174\231\179\187\231\187\159")
  self.SCGrowthTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SilverCreatureGrowthTable)
  self.OutsideAttributeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleAttributeTable)
  self.SCAttributeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SilverCreatureFightAttribute)
  self.ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  self.ItemCombineTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SilverCreatureCombineTable)
  LogDetail("\230\149\176\230\141\174\232\161\168\229\138\160\232\189\189\229\174\140\230\136\144")
  if self.SCGrowthTable == nil then
    _SP.Logger.LogCfgError("P_SilverCreatureGrowthTable", nil, nil, "SubModule_SilverCreature.s_CSM_SC_SCData:P_SilverCreatureGrowthTable is nil.")
  end
  if self.SCAttributeTable == nil then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:C_SilverCreatureFightAttribute is nil.")
  end
  if self.OutsideAttributeTable == nil then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:C_BattleAttributeTable is nil.")
  end
  if self.ItemTable == nil then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:P_ItemTable is nil.")
  end
  if self.ItemCombineTable == nil then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:P_ItemCombineTable is nil.")
  end
  LogDetail("\229\136\155\229\187\186SCDataContainer\229\174\185\229\153\168")
  self.SCDataContainer = SCDataContainer:new()
  self.BattleCreatureID = 0
  self.LastBattleCreatureID = 0
  local netMode = _SP.NetWork:IsNetMode()
  LogDetailFormat("\231\189\145\231\187\156\230\168\161\229\188\143\230\163\128\230\159\165: netMode=%s", tostring(netMode))
  if not netMode then
    LogDetail("\230\156\172\229\156\176\232\176\131\232\175\149\230\168\161\229\188\143\239\188\140\232\183\179\232\191\135\231\189\145\231\187\156\228\186\139\228\187\182\230\179\168\229\134\140")
  else
    LogDetail("\231\189\145\231\187\156\230\168\161\229\188\143\239\188\140\229\188\128\229\167\139\230\179\168\229\134\140\231\189\145\231\187\156\228\186\139\228\187\182\229\164\132\231\144\134\229\153\168")
    LogDetail("\231\189\145\231\187\156\228\186\139\228\187\182\229\164\132\231\144\134\229\153\168\230\179\168\229\134\140\229\174\140\230\136\144")
  end
  LogDetail("\229\136\157\229\167\139\229\140\150\229\167\148\230\137\152\229\175\185\232\177\161")
  self.OnSCDataChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAcquireNewSCDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSCCombinedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSCCollectFailDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSCDataBattleIDChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSCDataLeaveBattleIDChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.enterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  LogDetailFormat("OnConstruct\229\174\140\230\136\144 - BattleCreatureID=%d", self.BattleCreatureID)
  _SP.Logger.Log("SubModule_SilverCreature.s_CSM_SC_SCData:OnConstruct success.")
end

function s_CSM_SC_SCData:OnInitialize(waitingList)
  LogDetail("OnInitialize - \231\179\187\231\187\159\229\136\157\229\167\139\229\140\150")
end

function s_CSM_SC_SCData:OnInitializeNetworkData(waitingList)
end

function s_CSM_SC_SCData:OnActive()
end

function s_CSM_SC_SCData:OnClear(waitingList)
end

function s_CSM_SC_SCData:OnUnInitialize()
  LogDetail("OnUnInitialize - \229\188\128\229\167\139\229\143\141\229\136\157\229\167\139\229\140\150")
  _SP.NetWork:UnRegisterNetHandler(self.GetCSListRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.SCAddNtfEventID)
  _SP.NetWork:UnRegisterNetHandler(self.SCLevelUpEventID)
  _SP.NetWork:UnRegisterNetHandler(self.SCInBattleID)
  _SP.NetWork:UnRegisterNetHandler(self.SCLeaveBattleID)
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.enterWorldStateHandle)
  LogDetail("OnUnInitialize - \229\143\141\229\136\157\229\167\139\229\140\150\229\174\140\230\136\144")
end

function s_CSM_SC_SCData:GetSCAttributes(SCID, level, quality)
  local SCSFightAttributeID = self:GetSCAttributeID(SCID, level, quality)
  local SCSFightAttributeTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SilverCreatureFightAttribute, SCSFightAttributeID)
  if nil == SCSFightAttributeTableRow then
    _SP.Logger.LogCfgError("C_SilverCreatureFightAttribute", SCSFightAttributeID, nil, "SubModule_SilverCreature:s_CSM_SC_SCData:GetSCAttributes can't find fight attribute row with SCS Fight Attribute ID(%d).", SCSFightAttributeID)
    return
  end
  local InsideAttribute_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_InsideAttributeTable)
  if nil == InsideAttribute_table then
    _SP.Logger.LogCfgError("P_InsideAttributeTable", nil, nil, "SubModule_SilverCreature.s_CSM_SC_SCData:GetSCAttributes: InsideAttribute_table is nil.")
    return nil
  end
  local OutsideAttribute_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleAttributeTable)
  if nil == OutsideAttribute_table then
    _SP.Logger.LogCfgError("C_BattleAttributeTable", nil, nil, "SubModule_SilverCreature.s_CSM_SC_SCData:GetSCAttributes: InsideAttribute_table is nil.")
    return nil
  end
  local retAttrTable = {}
  for t_Id, Attribute in pairs(InsideAttribute_table) do
    local enum_key = Attribute.Attr_Enum
    if nil ~= SCSFightAttributeTableRow[enum_key] and nil ~= OutsideAttribute_table[t_Id] then
      local t_attri_value = _SP.CopyTable(OutsideAttribute_table[t_Id], {})
      t_attri_value.Value = SCSFightAttributeTableRow[enum_key]
      if t_attri_value.Value > 0 then
        retAttrTable[t_Id] = t_attri_value
      end
    end
  end
  return retAttrTable
end

function s_CSM_SC_SCData:OnReceiveSCList(msg)
  LogDetail("OnReceiveSCList - \230\148\182\229\136\176\230\182\178\233\147\182\231\148\159\231\137\169\229\136\151\232\161\168")
  if self.SCWaitingListHandle then
    self.SCWaitingListHandle:OnWaitingOver()
    LogDetail("\231\173\137\229\190\133\229\136\151\232\161\168\229\183\178\230\160\135\232\174\176\229\174\140\230\136\144")
  end
  if not msg or 0 ~= msg.result then
    _SP.Logger.LogError(string.format("SubModule_SilverCreature.s_CSM_SC_SCData:OnReceiveSCList: \230\142\165\230\148\182\229\164\177\232\180\165, result=%d", msg and msg.result or -1))
    return
  end
  local listCount = msg.silver_creature_info_list and #msg.silver_creature_info_list or 0
  LogDetailFormat("\230\148\182\229\136\176\230\182\178\233\147\182\231\148\159\231\137\169\230\149\176\233\135\143: %d, in_battle_uniq_id=%d", listCount, msg.in_battle_uniq_id or 0)
  self:UpdateSCData(msg.silver_creature_info_list, {})
  self.BattleCreatureID = msg.in_battle_uniq_id
  LogDetailFormat("OnReceiveSCList\229\174\140\230\136\144 - BattleCreatureID=%d", self.BattleCreatureID)
end

function s_CSM_SC_SCData:OnCreatureLevelUpNtf(msg)
  LogDetail("OnCreatureLevelUpNtf - \230\148\182\229\136\176\230\182\178\233\147\182\231\148\159\231\137\169\231\173\137\231\186\167\230\143\144\229\141\135\233\128\154\231\159\165")
  if msg and msg.silver_creature_list then
    local count = #msg.silver_creature_list
    LogDetailFormat("\231\173\137\231\186\167\230\143\144\229\141\135\230\149\176\233\135\143: %d", count)
    for i, creature in ipairs(msg.silver_creature_list) do
      LogDetailFormat("  [%d] uniq_id=%d, silver_creature_id=%d, level=%d", i, creature.uniq_id or 0, creature.silver_creature_id or 0, creature.level or 0)
    end
  else
    LogDetail("\232\173\166\229\145\138: \230\148\182\229\136\176\231\169\186\231\154\132\231\173\137\231\186\167\230\143\144\229\141\135\230\182\136\230\129\175")
  end
  self:UpdateSCData(msg.silver_creature_list, {})
  LogDetail("OnCreatureLevelUpNtf\229\164\132\231\144\134\229\174\140\230\136\144")
end

function s_CSM_SC_SCData:OnCreatureAddNtf(msg)
  LogDetail("OnCreatureAddNtf - \230\148\182\229\136\176\230\150\176\229\162\158\230\182\178\233\147\182\231\148\159\231\137\169\233\128\154\231\159\165")
  if msg and msg.add_list then
    local count = #msg.add_list
    LogDetailFormat("\230\150\176\229\162\158\230\182\178\233\147\182\231\148\159\231\137\169\230\149\176\233\135\143: %d", count)
    for i, creature in ipairs(msg.add_list) do
      LogDetailFormat("  [%d] uniq_id=%d, silver_creature_id=%d, level=%d", i, creature.uniq_id or 0, creature.silver_creature_id or 0, creature.level or 0)
    end
  else
    LogDetail("\232\173\166\229\145\138: \230\148\182\229\136\176\231\169\186\231\154\132\230\150\176\229\162\158\230\182\136\230\129\175")
  end
  self:UpdateSCData(msg.add_list, {})
  LogDetail("OnCreatureAddNtf\229\164\132\231\144\134\229\174\140\230\136\144")
end

function s_CSM_SC_SCData:OnSCReleased(msg)
  _SP.Logger.LogError("deprecated function, wait to be deleted: SubModule_SilverCreature.s_CSM_SC_SCData:OnSCReleased.")
end

function s_CSM_SC_SCData:OnSCCombined(msg)
  _SP.Logger.LogError("deprecated function, wait to be deleted: SubModule_SilverCreature.s_CSM_SC_SCData:OnSCCombined.")
end

function s_CSM_SC_SCData:OnSCDataChange(msg)
  _SP.Logger.LogError("deprecated function, wait to be deleted: SubModule_SilverCreature.s_CSM_SC_SCData:OnSCDataChange.")
  _SP.Logger.Log("SubModule_SilverCreature.s_CSM_SC_SCData:OnSCDataChange: SCData changed.")
  for _, v in ipairs(ChangeData.add_list) do
    self.OnAcquireNewSCDelegate:Broadcast(v.uniq_id)
  end
  self.OnSCDataChangedDelegate:Broadcast()
end

function s_CSM_SC_SCData:OnSCCollectFail(msg)
  _SP.Logger.LogError("deprecated function, wait to be deleted: SubModule_SilverCreature.s_CSM_SC_SCData:OnSCCollectFail.")
end

function s_CSM_SC_SCData:UpdateSCData(silver_creature_info_list, removeList)
  local addCount = silver_creature_info_list and #silver_creature_info_list or 0
  local removeCount = removeList and #removeList or 0
  LogDetailFormat("UpdateSCData - \230\155\180\230\150\176\230\182\178\233\147\182\231\148\159\231\137\169\230\149\176\230\141\174: \230\183\187\229\138\160=%d, \231\167\187\233\153\164=%d", addCount, removeCount)
  local bAnyChange = false
  for _, removed_bind_id in pairs(removeList or {}) do
    if self.SCDataContainer[removed_bind_id] ~= nil then
      local removedData = self.SCDataContainer[removed_bind_id]
      LogDetailFormat("\231\167\187\233\153\164\230\182\178\233\147\182\231\148\159\231\137\169: bind_id=%d, ID=%d, level=%d", removed_bind_id, removedData.ID or 0, removedData.level or 0)
      self.SCDataContainer:RemoveData(removed_bind_id)
      bAnyChange = true
      _SP.Logger.LogFormat("SubModule_SilverCreature.s_CSM_SC_SCData:UpdateSCData: remove silverCreature with bindID: {%q}", removed_bind_id)
    else
      LogDetailFormat("\232\173\166\229\145\138: \229\176\157\232\175\149\231\167\187\233\153\164\228\184\141\229\173\152\229\156\168\231\154\132\230\182\178\233\147\182\231\148\159\231\137\169 bind_id=%d", removed_bind_id)
    end
  end
  local addedCount = 0
  local updatedCount = 0
  for _, v in pairs(silver_creature_info_list) do
    local SC_ID = v.silver_creature_id
    local SCData = self.SCGrowthTable[SC_ID]
    if nil ~= SCData then
      local t_SCData = self.SCDataContainer[v.uniq_id]
      if not t_SCData then
        t_SCData = {
          bind_id = v.uniq_id,
          order_id = v.uniq_id,
          item_id = 0,
          ID = SC_ID and SC_ID or 0,
          level = v.level,
          quality = 1,
          cost = SCData.Cost,
          summonedID = SCData.SummonedID
        }
        self.SCDataContainer:AddData(t_SCData)
        addedCount = addedCount + 1
        LogDetailFormat("\230\150\176\229\162\158\230\182\178\233\147\182\231\148\159\231\137\169: uniq_id=%d, SC_ID=%d, level=%d, cost=%d", v.uniq_id, SC_ID, v.level, SCData.Cost)
      else
        local oldLevel = t_SCData.level
        t_SCData.level = v.level
        if oldLevel ~= v.level then
          updatedCount = updatedCount + 1
          LogDetailFormat("\230\155\180\230\150\176\230\182\178\233\147\182\231\148\159\231\137\169\231\173\137\231\186\167: uniq_id=%d, SC_ID=%d, level: %d -> %d", v.uniq_id, SC_ID, oldLevel, v.level)
        end
      end
    else
      LogDetailFormat("\232\173\166\229\145\138: \230\151\160\230\179\149\230\137\190\229\136\176\230\182\178\233\147\182\231\148\159\231\137\169\233\133\141\231\189\174\230\149\176\230\141\174 SC_ID=%d", SC_ID)
    end
  end
  if addedCount > 0 or updatedCount > 0 then
    LogDetailFormat("\230\149\176\230\141\174\229\143\152\230\155\180\231\187\159\232\174\161: \230\150\176\229\162\158=%d, \230\155\180\230\150\176=%d", addedCount, updatedCount)
    bAnyChange = true
  end
  LogDetailFormat("UpdateSCData\229\174\140\230\136\144 - \230\149\176\230\141\174\230\156\137\229\143\152\229\140\150: %s", tostring(bAnyChange))
  return bAnyChange
end

function s_CSM_SC_SCData:GetCombineComboToFitCostNeeded(costNeeded)
  local availableCombo = self:FindAvailableCombineCombo()
  for _, combo in ipairs(availableCombo) do
    local reducedCost = 0
    if self.SCDataContainer[combo[1]] == nil then
      _SP.Logger.Log("SubModule_SilverCreature.s_CSM_SC_SCData:GetCombineComboToFitCostNeeded: can not find silverCreature with BindID: %q", combo[1])
      return {}
    end
    if nil == self.SCCombineMap[self.SCDataContainer[combo[1]].item_id] then
      _SP.Logger.Log("SubModule_SilverCreature.s_CSM_SC_SCData:GetCombineComboToFitCostNeeded: can not find combine data with itemID: %q", self.SCDataContainer[combo[1]].item_id)
      return {}
    end
    local targetSCItemID = self.SCCombineMap[self.SCDataContainer[combo[1]].item_id].DstItemID
    if nil == self.ItemTable[targetSCItemID] then
      _SP.Logger.Log("SubModule_SilverCreature.s_CSM_SC_SCData:GetCombineComboToFitCostNeeded: can not find item with itemID: %q", targetSCItemID)
      return {}
    end
    local targetSCData = self.SCGrowthTable[tonumber(self.ItemTable[targetSCItemID].Param[1])]
    if nil == targetSCData then
      _SP.Logger.Log("SubModule_SilverCreature.s_CSM_SC_SCData:GetCombineComboToFitCostNeeded: can not find silverCreature with ID: %q", self.ItemTable[targetSCItemID].Param[1])
      return {}
    end
    local increasedCost = targetSCData.Cost
    for _, bind_id in ipairs(combo) do
      local SCData = self.SCDataContainer[bind_id]
      if SCData then
        local SCGrowthData = self.SCGrowthTable[SCData.ID]
        if SCGrowthData then
          reducedCost = reducedCost + SCGrowthData.Cost
        end
      end
    end
    if costNeeded <= -reducedCost + increasedCost then
      return combo
    end
  end
  return {}
end

local function GenerateCombinations(arr, num)
  local combinations = {}
  local n = #arr
  if 0 == num or num > n then
    return combinations
  end
  local indices = {}
  for i = 1, num do
    indices[i] = i
  end
  while true do
    local combo = {}
    for i = 1, num do
      combo[i] = arr[indices[i]]
    end
    table.insert(combinations, combo)
    local i = num
    while i > 0 and indices[i] == n - num + i do
      i = i - 1
    end
    if 0 == i then
      break
    end
    indices[i] = indices[i] + 1
    for j = i + 1, num do
      indices[j] = indices[j - 1] + 1
    end
  end
  return combinations
end

function s_CSM_SC_SCData:FindAvailableCombineCombo()
  if not self.SCCombineMap then
    self.SCCombineMap = {}
    for _, combineRow in pairs(self.ItemCombineTable) do
      local itemData = self.ItemTable[combineRow.ID]
      if itemData and itemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SilverCreature then
        self.SCCombineMap[combineRow.ID] = {
          DstItemID = combineRow.DstItemID,
          SrcItemNum = combineRow.SrcItemNum
        }
      end
    end
  end
  local SCList = self.SCDataContainer:GetAllSCData()
  local itemCountMap = {}
  local itemBindMap = {}
  for _, scItem in ipairs(SCList) do
    local itemID = scItem.item_id
    itemCountMap[itemID] = (itemCountMap[itemID] or 0) + 1
    if not itemBindMap[itemID] then
      itemBindMap[itemID] = {}
    end
    table.insert(itemBindMap[itemID], scItem.bind_id)
  end
  local retCombo = {}
  for itemID, combineData in pairs(self.SCCombineMap) do
    local requiredNum = combineData.SrcItemNum
    local availableCount = itemCountMap[itemID] or 0
    if requiredNum <= availableCount then
      local bindIDList = itemBindMap[itemID] or {}
      if requiredNum <= #bindIDList then
        local itemCombinations = self:GenerateCombinations(bindIDList, requiredNum)
        for _, combo in ipairs(itemCombinations) do
          table.insert(retCombo, combo)
        end
      end
    end
  end
  table.sort(retCombo, function(a, b)
    return a[1] < b[1]
  end)
  return retCombo
end

function s_CSM_SC_SCData:GetCombineDetail(addList, removeList)
  if not addList or 1 ~= #addList then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:GetCombineDetail: invalid addList.")
    return -1, {}
  end
  local cache_CombinedSCData = {}
  if removeList and #removeList > 0 then
    for _, bind_id in pairs(removeList) do
      if bind_id == self.SelectedSCBindID and self:GetSCDataByBindID(bind_id) then
        cache_CombinedSCData = {
          SCData = self.SCDataContainer[bind_id],
          SCShowAttributes = self:GetSCShowAttributesByBindID(bind_id)
        }
      end
    end
    if 0 == #cache_CombinedSCData then
      cache_CombinedSCData = {
        SCData = self.SCDataContainer[removeList[1]],
        SCShowAttributes = self:GetSCShowAttributesByBindID(removeList[1])
      }
    end
  end
  return addList[1].bind_id, cache_CombinedSCData
end

function s_CSM_SC_SCData:GetSCAttributeID(SCID, level, quality)
  return level + quality * 100 + SCID * 100000
end

function s_CSM_SC_SCData:UI_OnClickCombine()
  if self.bindIDsWaitingToCombine then
    self:CombineSC(self.bindIDsWaitingToCombine[1], self.bindIDsWaitingToCombine[2])
    self.bindIDsWaitingToCombine = nil
  end
end

function s_CSM_SC_SCData:UI_OnClickCancel()
  self.bindIDsWaitingToCombine = nil
end

function s_CSM_SC_SCData:ShowReplaceToast(newBindID, removedSCID)
  local SCData1 = self.SCDataContainer[newBindID]
  if nil == SCData1 then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:ShowReplaceToast: can not find silverCreature with BindID: %q", newBindID)
    return
  end
  local SCUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable)
  if nil == SCUITable then
    _SP.Logger.LogCfgError("C_SilverCreatureUITable", nil, nil, "SubModule_SilverCreature.s_CSM_SC_SCData:ShowReplaceToast: C_SilverCreatureUITable is nil")
    return
  end
  if nil == SCUITable[SCData1.ID] or nil == SCUITable[removedSCID] then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:ShowReplaceToast: can not find silverCreatureUI with ID: %q", SCData1.ID)
    return
  end
  if self:GetOtherSubModule("Popup") then
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1900999013, _SP.LocalizeUtil.LocalizeMark(0, 1), SCUITable[SCData1.ID].Name, SCUITable[removedSCID].Name)
  else
    _SP.Logger.LogWarn("SM_MidUpPop_AdventureLevel:ErrorCodeHandle self:GetOtherSubModule(Popup) is nil")
  end
end

function s_CSM_SC_SCData:GetBattleCreatureID()
  return self.BattleCreatureID
end

function s_CSM_SC_SCData:SetBattleCreatureID(battleID)
  local oldBattleID = self.BattleCreatureID
  self.BattleCreatureID = battleID
  LogDetailFormat("SetBattleCreatureID - \229\135\186\230\136\152ID\229\143\152\230\155\180: %d -> %d", oldBattleID, battleID)
  self.OnSCDataBattleIDChangedDelegate:Broadcast(self.BattleCreatureID)
  LogDetail("\229\135\186\230\136\152ID\229\143\152\230\155\180\229\167\148\230\137\152\229\183\178\229\185\191\230\146\173")
  local currentState = _SP.WorldStateSystem:GetCurrentWorldState()
  if currentState == UE.EWorldState.EWS_Focus and self.ParentSubModule then
    LogDetail("\229\189\147\229\137\141\229\164\132\228\186\142Focus\231\138\182\230\128\129\239\188\140\229\143\172\229\148\164\230\182\178\233\147\182\231\148\159\231\137\169")
    self.ParentSubModule:SummonAllSilverCreature()
  else
    LogDetailFormat("\229\189\147\229\137\141\231\138\182\230\128\129=%d\239\188\140\232\183\179\232\191\135\229\143\172\229\148\164", currentState)
  end
end

function s_CSM_SC_SCData:OnSCInBattleIDChange(msg)
  LogDetail("OnSCInBattleIDChange - \230\148\182\229\136\176\229\135\186\230\136\152\229\147\141\229\186\148")
  if msg and 0 == msg.result then
    LogDetailFormat("\229\135\186\230\136\152\230\136\144\229\138\159: uniq_id=%d", msg.uniq_id)
    _SP.Logger.Log(string.format("Log s_CSM_SC_SCData:OnSCInBattleIDChange -- uniq_id[%d]", msg.uniq_id))
    self:SetBattleCreatureID(msg.uniq_id)
  else
    local errorCode = msg and msg.result or -1
    LogDetailFormat("\229\135\186\230\136\152\229\164\177\232\180\165: error=%d", errorCode)
    _SP.Logger.Log(string.format("Log s_CSM_SC_SCData:OnSCInBattleIDChange -- msg.error[%d]", errorCode))
  end
end

function s_CSM_SC_SCData:SetSilverCreatureInBattle(unique_Id)
  LogDetailFormat("SetSilverCreatureInBattle - \232\174\190\231\189\174\229\135\186\230\136\152\230\182\178\233\147\182\231\148\159\231\137\169: unique_Id=%d", unique_Id or 0)
  if unique_Id and 0 ~= unique_Id then
    local msg = {uniq_id = unique_Id}
    LogDetail("\229\135\186\230\136\152\232\175\183\230\177\130\229\183\178\229\143\145\233\128\129")
  else
    LogDetail("unique_Id\230\151\160\230\149\136\239\188\140\232\183\179\232\191\135\229\143\145\233\128\129")
  end
end

function s_CSM_SC_SCData:SetSilverCreatureInBattleBySlot(slot)
  if slot and 0 ~= slot then
    for index, value in ipairs(self.SCDataContainer) do
      if index == slot then
        local unique_Id = value.bind_id
        self:SetSilverCreatureInBattle(unique_Id)
        break
      end
    end
  end
end

function s_CSM_SC_SCData:SetSilverCreatureLeaveBattleBySlot(slot)
  if slot and 0 ~= slot then
    for index, value in ipairs(self.SCDataContainer) do
      if index == slot then
        local unique_Id = value.bind_id
        self:SetSilverCreatureLeaveBattleByID(unique_Id)
        break
      end
    end
  end
end

function s_CSM_SC_SCData:SetSilverCreatureLeaveBattleByID(unique_Id)
  if unique_Id and 0 ~= unique_Id then
    local msg = {uniq_id = unique_Id}
  end
end

function s_CSM_SC_SCData:OnSCLeaveBattleIDChange(msg)
  LogDetail("OnSCLeaveBattleIDChange - \230\148\182\229\136\176\231\166\187\229\188\128\230\136\152\230\150\151\229\147\141\229\186\148")
  if msg and 0 == msg.result then
    LogDetailFormat("\231\166\187\229\188\128\230\136\152\230\150\151\230\136\144\229\138\159: uniq_id=%d, \229\189\147\229\137\141BattleCreatureID=%d", msg.uniq_id, self.BattleCreatureID)
    if msg.uniq_id == self.BattleCreatureID then
      self.BattleCreatureID = 0
      LogDetail("\230\184\133\231\169\186BattleCreatureID")
    end
    self.OnSCDataLeaveBattleIDChangedDelegate:Broadcast(msg.uniq_id)
    LogDetail("\231\166\187\229\188\128\230\136\152\230\150\151\229\167\148\230\137\152\229\183\178\229\185\191\230\146\173")
    _SP.Logger.Log(string.format("Log s_CSM_SC_SCData:OnSCLeaveBattleIDChange -- uniq_id[%d]", msg.uniq_id))
  else
    LogDetailFormat("\231\166\187\229\188\128\230\136\152\230\150\151\229\164\177\232\180\165: error=%d", msg and msg.result or -1)
  end
end

function s_CSM_SC_SCData:GetSCMaxLevelByID(bindID)
  if self.SCDataContainer[bindID] == nil then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCMaxLevelByID: can not find silverCreature with BindID: %q", bindID)
    return 0
  end
  local OwnedSCData = self.SCDataContainer[bindID]
  local TargetSCGrowthData = self.SCGrowthTable[OwnedSCData.ID]
  if nil == TargetSCGrowthData then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCMaxLevelByID: can not find silverCreatureGrowthData with silverCreatureID: %q", OwnedSCData.ID)
    return 0
  end
  local RealLevel = TargetSCGrowthData.Level + _SP.NetWork:GetWorldLevelCur() * TargetSCGrowthData.WorldLevelCoef
  return RealLevel
end

function s_CSM_SC_SCData:GetSCDataAttributeDesc(BindID, TransID)
  if nil == TransID then
    return {}
  end
  local SCdata = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillDamageInfo, TransID)
  if nil == SCdata then
    _SP.Logger.LogCfgError("C_SkillDamageInfo", TransID, nil, "SubModule_SilverCreature.s_CSM_SC_SCData:GetSCDataAttributeDesc: can not find skillDamageInfo with TransID: %q", TransID)
    return {}
  end
  local lv = self:GetSClevel(BindID)
  local Hit = SCdata.Hit
  if not Hit then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCDataAttributeDesc: can not find hit with Hit: %q", Hit)
    return {}
  end
  local DamageIds = SCdata.DamageId
  if not DamageIds then
    _SP.Logger.LogWarn("SubModule_SilverCreature.s_CSM_SC_SCData:GetSCDataAttributeDesc: can not find damageIds with DamageIds: %q", DamageIds)
    return {}
  end
  local AttributeDesc = {}
  local index = 1
  for _, id in pairs(DamageIds) do
    local DamageScales = 1
    local SCFightData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SkillDamageScalesInfo, id)
    if nil ~= SCFightData then
      local value = SCFightData.Lev_DamageScales
      local numbers = {}
      for num in value:gmatch("[%d%.]+") do
        table.insert(numbers, tonumber(num))
      end
      if nil ~= numbers[lv] then
        DamageScales = numbers[lv]
      end
    end
    local Hit = Hit[index]
    local value = 0
    if DamageScales and Hit then
      value = DamageScales * Hit
    end
    table.insert(AttributeDesc, value)
    index = index + 1
  end
  return AttributeDesc
end

function s_CSM_SC_SCData:OnEnterWorldState(fromState, toState)
  LogDetailFormat("OnEnterWorldState - \228\184\150\231\149\140\231\138\182\230\128\129\229\143\152\229\140\150: %d -> %d", fromState.EWS, toState.EWS)
  if fromState.EWS == UE.EWorldState.EWS_UISystem and toState.EWS == UE.EWorldState.EWS_Normal then
    LogDetailFormat("\228\187\142UI\231\179\187\231\187\159\229\136\135\230\141\162\229\136\176\230\153\174\233\128\154\231\138\182\230\128\129 - LastBattleID=%d, CurrentBattleID=%d", self.LastBattleCreatureID, self.BattleCreatureID)
    if self.LastBattleCreatureID ~= self.BattleCreatureID and self.ParentSubModule then
      LogDetail("\229\135\186\230\136\152ID\229\143\145\231\148\159\229\143\152\229\140\150\239\188\140\233\156\128\232\166\129\232\176\131\230\149\180\230\182\178\233\147\182\231\148\159\231\137\169")
      if 0 == self.BattleCreatureID then
        LogDetail("\229\143\150\230\182\136\229\143\172\229\148\164\230\137\128\230\156\137\230\182\178\233\147\182\231\148\159\231\137\169")
        self.ParentSubModule:UnSummonAllSilverCreature()
      else
        LogDetailFormat("\229\143\172\229\148\164\230\182\178\233\147\182\231\148\159\231\137\169: BattleCreatureID=%d", self.BattleCreatureID)
        self.ParentSubModule:SummonAllSilverCreature()
      end
    end
  elseif toState.EWS == UE.EWorldState.EWS_UISystem then
    LogDetailFormat("\232\191\155\229\133\165UI\231\179\187\231\187\159\231\138\182\230\128\129\239\188\140\231\188\147\229\173\152\229\189\147\229\137\141BattleCreatureID=%d", self.BattleCreatureID)
    self.LastBattleCreatureID = self.BattleCreatureID
  end
end

return s_CSM_SC_SCData

local s_CSM_V_HorseSkillRedDot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local HorseSkillTreeSystemClass = require("Module/CommonSubModule/SubModule_HorseSkillTreeUI/ModuleSystem/s_CSM_HSTUI_SkillTreeSystem")
local ConnectType = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

function s_CSM_V_HorseSkillRedDot:OnConstruct()
  self.bReady = false
  self.bActive = false
  self.bDirty = true
  self.bBagReady = false
  self.bUnlockReady = false
  self._NetHandles = {
    _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ITEM_BAG_GET_LIST.cmd, self, self._OnBagSnapshot),
    _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_UNLOCK_DATA_GET.cmd, self, self._OnUnlockSnapshot),
    _SP.NetWork:RegisterNetHandler(ConnectType.ConnectEvent.DisConnected, self, self._OnDisconnected),
    _SP.NetWork:RegisterNetHandler(ConnectType.ConnectEvent.OnEstablish, self, self._OnConnected)
  }
end

function s_CSM_V_HorseSkillRedDot:OnInitialize()
  self._RedDotConfig = self.SubModuleConfig and self.SubModuleConfig.HorseSkillTreeRedDotConfig
  self._WorldSkillTree = self:GetOtherSubModule("WorldSkillTree")
  self._Bag = self:GetOtherSubModule("PlayerDetailDataModule")
  self._GlobalEvent = self:GetOtherSubModule("GlobalEvent")
  self._RedDotUI = self:GetOtherSubModule("RedDotUI")
  self._Calculator = HorseSkillTreeSystemClass:New()
  self._Calculator:OnConstruct()
  self._Calculator.PlayerDetailDataModule = self._Bag
  self._Calculator.GlobalEventModule = self._GlobalEvent
  self._Calculator.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if self._WorldSkillTree then
    self._TreeHandle = self._WorldSkillTree:RegisterTreeDataChangedDelegate(self, self._OnTreeDataChanged)
    self._WorldSkillTree:Request_WorldSkillTreeData()
  end
  if self._Bag then
    self._BagHandle = self._Bag:RegisterOnBagItemChanged(self, self._OnBagItemChanged)
    self._TimedItemHandle = self._Bag:RegisterOnTimedItemStateChanged(self, self._MarkDirty)
  end
  if self._GlobalEvent then
    self._UnlockHandle = self._GlobalEvent:RegisterUnlockConditionChange(self, self._MarkDirty)
  end
  self._TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self:_MarkDirty()
end

function s_CSM_V_HorseSkillRedDot:_MarkDirty()
  self.bDirty = true
end

function s_CSM_V_HorseSkillRedDot:_OnBagItemChanged(ChangedItems)
  if self.bDirty then
    return
  end
  if self._CostItemIDSet == nil or type(ChangedItems) ~= "table" or 0 == #ChangedItems then
    self:_MarkDirty()
    return
  end
  for _, Item in pairs(ChangedItems) do
    local ItemID = type(Item) == "table" and tonumber(Item.ItemID or Item.item_id) or nil
    if nil == ItemID or ItemID <= 0 or self._CostItemIDSet[ItemID] then
      self:_MarkDirty()
      return
    end
  end
end

function s_CSM_V_HorseSkillRedDot:_BuildCostItemIDSet()
  self._CostItemIDSet = nil
  local Calculator = self._Calculator
  if type(Calculator.NodeTable) ~= "table" or "table" ~= type(Calculator.NodeLevelTable) then
    return
  end
  local ItemIDSet = {}
  for _, Node in pairs(Calculator.NodeList) do
    if not Node.IsMaxLevel then
      for _, Cost in ipairs(Node.CostItems or {}) do
        local ItemID = tonumber(Cost.ItemID)
        if nil == ItemID or ItemID <= 0 then
          return
        end
        ItemIDSet[ItemID] = true
      end
      if nil ~= Node.CurrencyCost then
        local ItemID = tonumber(Node.CurrencyCost.ItemID)
        if nil == ItemID or ItemID <= 0 then
          return
        end
        ItemIDSet[ItemID] = true
      end
    end
  end
  self._CostItemIDSet = ItemIDSet
end

function s_CSM_V_HorseSkillRedDot:_OnTreeDataChanged(TreeType, Reason)
  local Config = self._RedDotConfig
  if nil == Config or nil == TreeType or TreeType == Config.TreeType then
    self._CostItemIDSet = nil
    if "DataInvalidated" == Reason then
      self.bReady = false
      self.bActive = false
      self:_Publish()
    end
    self:_MarkDirty()
  end
end

function s_CSM_V_HorseSkillRedDot:_OnBagSnapshot(Msg)
  self.bBagReady = nil ~= Msg and 0 == Msg.result
  self:_MarkDirty()
end

function s_CSM_V_HorseSkillRedDot:_OnUnlockSnapshot(Msg)
  self.bUnlockReady = nil ~= Msg and 0 == Msg.result
  self:_MarkDirty()
end

function s_CSM_V_HorseSkillRedDot:_OnDisconnected()
  self._CostItemIDSet = nil
  self.bBagReady = false
  self.bUnlockReady = false
  self.bReady = false
  self.bActive = false
  self:_Publish()
  self:_MarkDirty()
end

function s_CSM_V_HorseSkillRedDot:_OnConnected()
  self._CostItemIDSet = nil
  self.bBagReady = false
  self.bUnlockReady = false
  self.bReady = false
  self.bActive = false
  self:_Publish()
  if nil ~= self._WorldSkillTree then
    self._WorldSkillTree:Request_WorldSkillTreeData()
  end
  self:_MarkDirty()
end

function s_CSM_V_HorseSkillRedDot:OnCoreTick()
  if self.bDirty then
    self:RefreshHorseSkillRedDot()
  end
end

function s_CSM_V_HorseSkillRedDot:GetHorseSkillTreeRedDotState()
  return self.bActive == true, true == self.bReady
end

function s_CSM_V_HorseSkillRedDot:RefreshHorseSkillRedDot()
  self.bDirty = false
  if self._RedDotUI == nil then
    self._RedDotUI = self:GetOtherSubModule("RedDotUI")
  end
  if nil == self._WorldSkillTree then
    self._WorldSkillTree = self:GetOtherSubModule("WorldSkillTree")
  end
  local Calculator = self._Calculator
  local WorldSkillTree = self._WorldSkillTree
  local Config = self._RedDotConfig
  if nil ~= Calculator then
    Calculator:_BuildStaticTableIndex()
  end
  self.bReady = nil ~= Calculator and nil ~= WorldSkillTree and nil ~= Config and WorldSkillTree:IsTreeDataReady()
  self.bActive = false
  self._CostItemIDSet = nil
  if self.bReady then
    local TreeInfo = WorldSkillTree:GetTreeInfo(Config.TreeType)
    local bFallbackTree = nil == TreeInfo
    if bFallbackTree then
      TreeInfo = {
        tree_type = Config.TreeType,
        nodes = {}
      }
    end
    Calculator.HasRedDot = nil
    Calculator:BuildTreeData(TreeInfo)
    self.bActive = Calculator.HasRedDot == true
    self:_BuildCostItemIDSet()
  end
  self:_Publish()
  return self.bActive, self.bReady
end

function s_CSM_V_HorseSkillRedDot:_Publish()
  local Infos = self:GetHorseSkillRedDotInfos()
  local Info = Infos[1]
  if self._RedDotUI and nil ~= Info and nil ~= Info.DynamicID then
    self._RedDotUI:AddDynamicRedDotNode(Info.RedDotConfigType, Info.DynamicID)
    self._RedDotUI:SetRedDotActive(Info.RedDotConfigType, Info.DynamicID, self.bActive, "s_CSM_V_HorseSkillRedDot:RefreshHorseSkillRedDot")
  end
end

function s_CSM_V_HorseSkillRedDot:GetHorseSkillRedDotInfos()
  local Config = not self._RedDotConfig and self.SubModuleConfig and self.SubModuleConfig.HorseSkillTreeRedDotConfig
  if nil == Config or nil == Config.RedDotConfigType or nil == Config.DynamicID then
    return {}
  end
  return {
    {
      RedDotConfigType = Config.RedDotConfigType,
      DynamicID = Config.DynamicID
    }
  }
end

function s_CSM_V_HorseSkillRedDot:OnUnInitialize()
  if self._TickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._TickHandle)
  end
  for _, Handle in ipairs(self._NetHandles or {}) do
    _SP.NetWork:UnRegisterNetHandler(Handle)
  end
  if self._WorldSkillTree and self._TreeHandle then
    self._WorldSkillTree:UnRegisterTreeDataChangedDelegate(self._TreeHandle)
  end
  if self._Bag then
    if self._BagHandle then
      self._Bag:UnRegisterOnBagItemChanged(self._BagHandle)
    end
    if self._TimedItemHandle then
      self._Bag:UnRegisterOnTimedItemStateChanged(self._TimedItemHandle)
    end
  end
  if self._GlobalEvent and self._UnlockHandle then
    self._GlobalEvent:UnregisterUnlockConditionChange(self._UnlockHandle)
  end
  self.bActive = false
  self.bReady = false
  self:_Publish()
  self._NetHandles = nil
  self._WorldSkillTree = nil
  self._Bag = nil
  self._GlobalEvent = nil
  self._RedDotUI = nil
  self._Calculator = nil
  self._CostItemIDSet = nil
end

return s_CSM_V_HorseSkillRedDot

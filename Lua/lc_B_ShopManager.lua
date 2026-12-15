local lc_B_ShopManager = {}

function lc_B_ShopManager:OnConstruct(LCGRandom, config)
  self.LCGRandom = LCGRandom
  self.Config = config
  self.ShopItems = {}
  self.RefreshCost = config.GameConstants.ShopRefreshCost
  self.RefreshTimes = 0
  self.CurrentShopID = 0
  self.DropGroupCache = {}
  self:_BuildDropGroupCache()
end

function lc_B_ShopManager:_BuildDropGroupCache()
  local dropTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroShopDropTable)
  if not dropTable then
    return
  end
  for _, row in pairs(dropTable) do
    local group = self.DropGroupCache[row.DropID]
    if not group then
      group = {
        entries = {},
        totalWeight = 0
      }
      self.DropGroupCache[row.DropID] = group
    end
    table.insert(group.entries, row)
    group.totalWeight = group.totalWeight + (row.Value or 0)
  end
end

function lc_B_ShopManager:_WeightedRandom(dropID)
  local group = self.DropGroupCache[dropID]
  if not group or group.totalWeight <= 0 then
    return nil
  end
  local roll = self.LCGRandom:randomInt(group.totalWeight)
  local cumulative = 0
  for _, entry in ipairs(group.entries) do
    cumulative = cumulative + (entry.Value or 0)
    if roll <= cumulative then
      return entry
    end
  end
  return group.entries[#group.entries]
end

function lc_B_ShopManager:_RollEdition(editionValue)
  if not editionValue or 0 == #editionValue then
    return 1
  end
  local totalWeight = 0
  for _, w in ipairs(editionValue) do
    totalWeight = totalWeight + (w or 0)
  end
  if totalWeight <= 0 then
    return 1
  end
  local roll = self.LCGRandom:randomInt(totalWeight)
  local cumulative = 0
  for i, w in ipairs(editionValue) do
    cumulative = cumulative + (w or 0)
    if roll <= cumulative then
      return i
    end
  end
  return 1
end

function lc_B_ShopManager:RefreshShop(shopID, gameManager)
  self.ShopItems = {}
  local shopConfig = self:_FindShopConfig(shopID)
  if not shopConfig then
    _SP.Logger.LogError(string.format("[ShopManager] \230\156\170\230\137\190\229\136\176 ShopID=%s \231\154\132\229\149\134\229\186\151\233\133\141\231\189\174", tostring(shopID)))
    return
  end
  self.CurrentShopID = shopID
  local ownedJokerTypes = {}
  if gameManager then
    for _, joker in ipairs(gameManager.JokerSlots) do
      ownedJokerTypes[joker.JokerType] = true
    end
  end
  local usedJokerTypes = {}
  local EShopItemType = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType
  local slotDropIDs = {
    shopConfig.Slot1DropId,
    shopConfig.Slot2DropId,
    shopConfig.Slot3DropId,
    shopConfig.Slot4DropId
  }
  for slotIdx, dropID in ipairs(slotDropIDs) do
    if dropID and dropID > 0 then
      local item = self:_GenerateFromDrop(dropID, ownedJokerTypes, usedJokerTypes, slotIdx)
      if item then
        if item.Type == EShopItemType.Joker and item.Data.JokerType then
          usedJokerTypes[item.Data.JokerType] = true
        end
        table.insert(self.ShopItems, item)
      end
    end
  end
end

function lc_B_ShopManager:_FindShopConfig(shopID)
  local shopTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroShopTable)
  if not shopTable then
    return nil
  end
  for _, row in pairs(shopTable) do
    if row.ShopID == shopID then
      return row
    end
  end
  return nil
end

function lc_B_ShopManager:_GenerateFromDrop(dropID, ownedJokerTypes, usedJokerTypes, slotIdx)
  ownedJokerTypes = ownedJokerTypes or {}
  usedJokerTypes = usedJokerTypes or {}
  slotIdx = slotIdx or 0
  local group = self.DropGroupCache[dropID]
  if not group then
    _SP.Logger.LogFormat("[Shop:Slot%d] DropID=%d \230\151\160\230\142\137\232\144\189\231\187\132", slotIdx, dropID)
    return nil
  end
  local EShopItemType = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType
  local JokersTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroJokersTable)
  local filteredEntries = {}
  local filteredWeight = 0
  local jokerExcludedCount = 0
  for _, entry in ipairs(group.entries) do
    local excluded = false
    if entry.Type == EShopItemType.Joker and JokersTable then
      local jokerConfig = JokersTable[entry.SkuID]
      if jokerConfig then
        local jType = jokerConfig.Type
        if ownedJokerTypes[jType] or usedJokerTypes[jType] then
          excluded = true
          jokerExcludedCount = jokerExcludedCount + 1
        end
      end
    end
    if not excluded then
      table.insert(filteredEntries, entry)
      filteredWeight = filteredWeight + (entry.Value or 0)
    end
  end
  if jokerExcludedCount > 0 then
    _SP.Logger.LogFormat("[Shop:Slot%d] DropID=%d \232\191\135\230\187\164\229\183\178\230\156\137/\229\183\178\231\148\168\229\176\143\228\184\145: \230\142\146\233\153\164%d\228\184\170, \229\137\169\228\189\153%d\228\184\170\229\128\153\233\128\137", slotIdx, dropID, jokerExcludedCount, #filteredEntries)
  end
  if 0 == #filteredEntries then
    _SP.Logger.LogFormat("[Shop:Slot%d] DropID=%d \230\137\128\230\156\137\229\176\143\228\184\145\229\183\178\230\139\165\230\156\137/\229\183\178\231\148\168\239\188\140fallback \229\136\176\230\152\159\231\144\131/\229\161\148\231\189\151", slotIdx, dropID)
    return self:_GenerateFallbackItem(slotIdx)
  end
  local roll = self.LCGRandom:randomInt(filteredWeight)
  local cumulative = 0
  local selectedEntry = filteredEntries[#filteredEntries]
  for _, entry in ipairs(filteredEntries) do
    cumulative = cumulative + (entry.Value or 0)
    if roll <= cumulative then
      selectedEntry = entry
      break
    end
  end
  local edition = 1
  if selectedEntry.Type == EShopItemType.Joker then
    edition = self:_RollEdition(selectedEntry.EditionValue)
  end
  local item
  if selectedEntry.Type == EShopItemType.Joker then
    item = self:_GenerateJokerItem(selectedEntry.SkuID, edition)
    if item then
      local jName = _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerType, item.Data.JokerType) or tostring(item.Data.JokerType)
      local editionName = _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.EBalatroJokerEdition, edition) or "Normal"
      _SP.Logger.LogFormat("[Shop:Slot%d] \231\148\159\230\136\144\229\176\143\228\184\145: %s (ID=%d, $%d, Edition=%s)", slotIdx, jName, selectedEntry.SkuID, item.Data.Price, editionName)
    end
  elseif selectedEntry.Type == EShopItemType.Planet then
    item = self:_GeneratePlanetItem(selectedEntry.SkuID)
    if item then
      local pName = _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.EBalatroPlanetType, item.Data.PlanetType) or tostring(item.Data.PlanetType)
      _SP.Logger.LogFormat("[Shop:Slot%d] \231\148\159\230\136\144\230\152\159\231\144\131: %s (ID=%d, $%d)", slotIdx, pName, selectedEntry.SkuID, item.Data.Price)
    end
  elseif selectedEntry.Type == EShopItemType.Tarot then
    item = self:_GenerateTarotItem(selectedEntry.SkuID)
    if item then
      local tName = _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType, item.Data.TarotType) or tostring(item.Data.TarotType)
      _SP.Logger.LogFormat("[Shop:Slot%d] \231\148\159\230\136\144\229\161\148\231\189\151: %s (ID=%d, $%d)", slotIdx, tName, selectedEntry.SkuID, item.Data.Price)
    end
  elseif selectedEntry.Type == EShopItemType.Package then
    item = self:_GeneratePackageItem(selectedEntry.SkuID)
    if item then
      _SP.Logger.LogFormat("[Shop:Slot%d] \231\148\159\230\136\144\229\141\161\229\140\133: CardID=%s ($%d)", slotIdx, tostring(item.Data.CardID), item.Data.Price)
    end
  elseif selectedEntry.Type == EShopItemType.Poker then
    item = self:_GeneratePokerItem(selectedEntry.SkuID)
    if item then
      _SP.Logger.LogFormat("[Shop:Slot%d] \231\148\159\230\136\144\230\137\145\229\133\139: %d-%d ($%d)", slotIdx, item.Data.Suit, item.Data.Number, item.Data.Price)
    end
  end
  return item
end

function lc_B_ShopManager:_GenerateFallbackItem(slotIdx)
  local group = self.DropGroupCache[2]
  if group and #group.entries > 0 then
    local entry = self:_WeightedRandom(2)
    if entry then
      local EShopItemType = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType
      local item
      if entry.Type == EShopItemType.Planet then
        item = self:_GeneratePlanetItem(entry.SkuID)
        if item then
          local pName = _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.EBalatroPlanetType, item.Data.PlanetType) or tostring(item.Data.PlanetType)
          _SP.Logger.LogFormat("[Shop:Slot%d] Fallback \231\148\159\230\136\144\230\152\159\231\144\131: %s ($%d)", slotIdx, pName, item.Data.Price)
        end
      elseif entry.Type == EShopItemType.Tarot then
        item = self:_GenerateTarotItem(entry.SkuID)
        if item then
          local tName = _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.EBalatroTarotType, item.Data.TarotType) or tostring(item.Data.TarotType)
          _SP.Logger.LogFormat("[Shop:Slot%d] Fallback \231\148\159\230\136\144\229\161\148\231\189\151: %s ($%d)", slotIdx, tName, item.Data.Price)
        end
      end
      return item
    end
  end
  _SP.Logger.LogFormat("[Shop:Slot%d] Fallback \229\164\177\232\180\165\239\188\154\230\151\160\229\143\175\231\148\168\231\154\132\230\152\159\231\144\131/\229\161\148\231\189\151\230\177\160", slotIdx)
  return nil
end

function lc_B_ShopManager:_GenerateJokerItem(skuID, edition)
  local jokerConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroJokersTable, skuID)
  if not jokerConfig then
    return nil
  end
  local lc_B_JokerBase = require("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
  local effectiveEdition = edition or 1
  return {
    Type = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Joker,
    Data = {
      ID = jokerConfig.ID,
      JokerID = skuID,
      JokerType = jokerConfig.Type,
      Quality = jokerConfig.Quality,
      Price = lc_B_JokerBase._PickPriceByEdition(jokerConfig.BuyPrice, effectiveEdition),
      Edition = effectiveEdition
    }
  }
end

function lc_B_ShopManager:_GeneratePlanetItem(skuID)
  local planetConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPlanetsTable, skuID)
  if not planetConfig then
    return nil
  end
  return {
    Type = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Planet,
    Data = {
      ID = planetConfig.ID,
      PlanetType = planetConfig.Type,
      Quality = planetConfig.Quality,
      Price = planetConfig.BuyPrice,
      Sale = planetConfig.SellPrice or 0,
      TargetHandType = planetConfig.TargetHandType
    }
  }
end

function lc_B_ShopManager:_GenerateTarotItem(skuID)
  local tarotConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroTarotsTable, skuID)
  if not tarotConfig then
    return nil
  end
  return {
    Type = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Tarot,
    Data = {
      ID = tarotConfig.ID,
      TarotType = tarotConfig.Type,
      Quality = tarotConfig.Quality,
      Price = tarotConfig.BuyPrice,
      Sale = tarotConfig.Sale or 0
    }
  }
end

function lc_B_ShopManager:_GeneratePackageItem(skuID)
  local packageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroCardPackgeTable)
  if not packageTable then
    return nil
  end
  local packageConfig
  for _, row in pairs(packageTable) do
    if row.CardID == skuID then
      packageConfig = row
      break
    end
  end
  if not packageConfig then
    return nil
  end
  return {
    Type = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Package,
    Data = {
      ID = packageConfig.ID,
      CardID = packageConfig.CardID,
      DropID = packageConfig.DropID,
      DropNum = packageConfig.DropNum,
      RewardNum = packageConfig.RewardNum,
      Price = packageConfig.Price
    }
  }
end

function lc_B_ShopManager:_GeneratePokerItem(skuID)
  local constants = self.Config.GameConstants
  local suit = self.LCGRandom:randomInt(constants.PokerSuitCount)
  local number = self.LCGRandom:randomInt(constants.PokerNumberCount)
  return {
    Type = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Poker,
    Data = {
      Number = number,
      Suit = suit,
      BuffType = nil,
      Price = constants.PokerBasePrice
    }
  }
end

function lc_B_ShopManager:BuyItem(itemIndex, gameManager)
  local item = self.ShopItems[itemIndex]
  if not item then
    return false
  end
  local price = item.Data.Price
  if price > gameManager.CurrentMoney then
    return false
  end
  gameManager.CurrentMoney = gameManager.CurrentMoney - price
  local EShopItemType = _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType
  if item.Type == EShopItemType.Joker then
    local success = gameManager:AddJoker(item.Data.JokerID or item.Data.JokerType, item.Data.Edition)
    if success then
      table.remove(self.ShopItems, itemIndex)
    end
    return success
  elseif item.Type == EShopItemType.Planet then
    table.insert(gameManager.PendingPlanets, item)
    table.remove(self.ShopItems, itemIndex)
    return true
  elseif item.Type == EShopItemType.Tarot or item.Type == EShopItemType.Spectral then
    if #gameManager.ConsumableSlots >= gameManager.MaxConsumableSlots then
      gameManager.CurrentMoney = gameManager.CurrentMoney + price
      return false
    end
    table.insert(gameManager.ConsumableSlots, item)
    table.remove(self.ShopItems, itemIndex)
    return true
  elseif item.Type == EShopItemType.Poker then
    gameManager:AddPokerToHand(item.Data.Number, item.Data.Suit, item.Data.BuffType)
    table.remove(self.ShopItems, itemIndex)
    return true
  elseif item.Type == EShopItemType.Package then
    table.remove(self.ShopItems, itemIndex)
    return true
  end
  return false
end

function lc_B_ShopManager:RefreshShopManual(gameManager)
  if gameManager.CurrentMoney < self.RefreshCost then
    return false
  end
  gameManager.CurrentMoney = gameManager.CurrentMoney - self.RefreshCost
  self.RefreshTimes = self.RefreshTimes + 1
  local costAdd = self.Config.GameConstants.ShopRefreshCostAdd or 0
  self.RefreshCost = self.RefreshCost + costAdd
  self:RefreshShop(self.CurrentShopID or 100, gameManager)
  return true
end

return lc_B_ShopManager

local ItemComposeDisplayContext = {}
ItemComposeDisplayContext.__metatable = false
ItemComposeDisplayContext.__index = ItemComposeDisplayContext

function ItemComposeDisplayContext:__newindex(key, value)
  _SP.Logger.LogWarn("[ItemComposeDisplayContext] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function ItemComposeDisplayContext:__tostring()
  return self:ToString()
end

function ItemComposeDisplayContext.New()
  local instance = setmetatable({
    ComposeCount = 1,
    CostItemMap = {},
    MoneyCountCache = _SP.NetWork:GetMoneyAmount(_SP.DataManager.DataEnumTypeConfig.MoneyType.Coins),
    RecipeUnlockCache = {},
    ItemCountCache = {},
    LimitCountRemainCache = {},
    LimitCountMaxCache = {},
    CanComposeCache = {}
  }, ItemComposeDisplayContext)
  return instance
end

function ItemComposeDisplayContext:SetType(type_data, recipe_group, group_current, recipe_data)
  rawset(self, "Type", type_data)
  self:SetRecipeGroup(recipe_group, group_current, recipe_data)
end

function ItemComposeDisplayContext:SetRecipeGroup(recipe_group, group_current, recipe_data)
  rawset(self, "RecipeGroup", recipe_group)
  if nil == group_current then
    group_current = next(recipe_group)
  end
  self:SetGroupCurrent(group_current, recipe_data)
end

function ItemComposeDisplayContext:SetGroupCurrent(group_current, recipe_data)
  rawset(self, "GroupCurrent", group_current)
  self:SetRecipeData(recipe_data or self.RecipeCurrent)
end

function ItemComposeDisplayContext:SetRecipeData(recipe_data)
  local found = false
  for group, recipe_data_list in pairs(self.RecipeGroup) do
    if group == self.GroupCurrent then
      for _, existing_recipe_data in ipairs(recipe_data_list) do
        if existing_recipe_data == recipe_data then
          found = true
          break
        end
      end
      break
    end
  end
  if not found then
    recipe_data = self.RecipeGroup[self.GroupCurrent][1]
  end
  rawset(self, "ComposeCount", 1)
  rawset(self, "RecipeCurrent", recipe_data)
  self:AutoUpdateCostItemMap()
end

function ItemComposeDisplayContext:AutoUpdateCostItemMap()
  if self.RecipeCurrent ~= nil and self.RecipeCurrent:IsFixedCost() then
    self.RecipeCurrent:FillFixedCostItemMap(self.CostItemMap)
  else
    _SP.SPUtil.ResetTable(self.CostItemMap)
  end
end

function ItemComposeDisplayContext:ResetCache()
  self.MoneyCountCache = 0
  _SP.SPUtil.ResetTable(self.RecipeUnlockCache)
  _SP.SPUtil.ResetTable(self.ItemCountCache)
  _SP.SPUtil.ResetTable(self.LimitCountRemainCache)
  _SP.SPUtil.ResetTable(self.LimitCountMaxCache)
  _SP.SPUtil.ResetTable(self.CanComposeCache)
end

return ItemComposeDisplayContext

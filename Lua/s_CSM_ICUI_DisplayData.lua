local s_CSM_ICUI_DisplayData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_ICUI_DisplayData:OnConstruct()
  s_CSM_ICUI_DisplayData.Instance = self
  self.ItemComposeTypeDisplayDataClass = require("Module/CommonSubModule/SubModule_ItemComposeUI/ModuleSystem/Data/ItemComposeTypeDisplayData")
  self.ItemComposeRecipeDisplayDataClass = require("Module/CommonSubModule/SubModule_ItemComposeUI/ModuleSystem/Data/ItemComposeRecipeDisplayData")
  self.ItemComposeCostDisplayDataClass = require("Module/CommonSubModule/SubModule_ItemComposeUI/ModuleSystem/Data/ItemComposeCostDisplayData")
  self.ItemComposeDisplayContextClass = require("Module/CommonSubModule/SubModule_ItemComposeUI/ModuleSystem/Data/ItemComposeDisplayContext")
  self._type_data_list = {}
  local ItemComposeTypeEnum = _SP.DataManager.DataEnumTypeConfig.ItemComposeType
  for _, item_compose_type in pairs(ItemComposeTypeEnum) do
    local type_data = self.ItemComposeTypeDisplayDataClass.New(item_compose_type)
    if nil ~= type_data then
      self._type_data_list[#self._type_data_list + 1] = type_data
    end
  end
  _SP.SPUtil.SortByField(self._type_data_list, "Order", true)
  self._context = nil
end

function s_CSM_ICUI_DisplayData:OnInitialize()
  self._money_count_changed_bind_id = _SP.NetWork:GetMoneyDelegate(_SP.DataManager.DataEnumTypeConfig.MoneyType.Coins):Register(self, self.OnMoneyCountChanged)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule ~= nil then
    self._bag_item_changed_bind_id = self.PlayerDetailDataModule:RegisterOnBagItemChanged(self, self.OnBagItemChanged)
  else
    _SP.Logger.LogError("s_CSM_ICUI_DisplayData:OnInitialize: PlayerDetailData sub module not found !")
  end
  self.PeriodicCountLimitModule = self:GetOtherSubModule("PeriodicCountLimit")
  if nil ~= self.PeriodicCountLimitModule then
    self._limit_count_changed_bind_id = self.PeriodicCountLimitModule:RegisterCountChangedDelegate(self, self.OnLimitCountChanged)
  else
    _SP.Logger.LogError("s_CSM_ICUI_DisplayData:OnInitialize: PeriodicCountLimit sub module not found !")
  end
  self.ItemComposeModule = self:GetOtherSubModule("ItemCompose")
  if nil ~= self.ItemComposeModule then
    self._recipe_unlock_bind_id = self.ItemComposeModule:RegisterRecipeUnlockDelegate(self, self.OnRecipeUnlock)
    self._compose_result_bind_id = self.ItemComposeModule:RegisterComposeResultDelegate(self, self.OnComposeResult)
  else
    _SP.Logger.LogError("s_CSM_ICUI_DisplayData:OnInitialize: ItemCompose sub module not found !")
  end
  self._recipe_shortcut_flow = self.ParentSubModule:BuildBusinessFlow("RecipeShortcutFlow")
  self._recipe_shortcut_flow:RegisterStep("DisableInput", self.ParentSubModule, self.ParentSubModule.DisableItemComposeUIInput, 0)
  self._recipe_shortcut_flow:RegisterStep("PlayAnimation", self, self.RecipeShortcutFlow_PlayAnimation, 0.5)
  self._recipe_shortcut_flow:RegisterStep("UpdateCurrentRecipe", self, self.RecipeShortcutFlow_UpdateCurrentRecipe, 0)
  self._recipe_shortcut_flow:RegisterFinal(self.ParentSubModule, self.ParentSubModule.EnableItemComposeUIInput)
  self._recipe_execute_flow = self.ParentSubModule:BuildBusinessFlow("RecipeExecuteFlow")
  self._recipe_execute_flow:RegisterStep("DisableInput", self.ParentSubModule, self.ParentSubModule.DisableItemComposeUIInput, 0)
  self._recipe_execute_flow:RegisterStep("RequestCompose", self, self.RecipeExecuteFlow_RequestCompose, 10)
  self._recipe_execute_flow:RegisterStep("ShowComposeResult", self, self.RecipeExecuteFlow_ShowComposeResult, 0)
  self._recipe_execute_flow:RegisterFinal(self.ParentSubModule, self.ParentSubModule.EnableItemComposeUIInput)
  self.InitializeItemComposeDisplayEvent = _SP.DeclarationUtil.LuaDelegate()
end

function s_CSM_ICUI_DisplayData:OnCoreTick(delta_time)
  self._recipe_shortcut_flow:Tick(delta_time)
  self._recipe_execute_flow:Tick(delta_time)
end

function s_CSM_ICUI_DisplayData:OnUnInitialize()
  _SP.NetWork:GetMoneyDelegate(_SP.DataManager.DataEnumTypeConfig.MoneyType.Coins):UnRegister(self._money_count_changed_bind_id)
  if self.PlayerDetailDataModule ~= nil then
    self.PlayerDetailDataModule:UnRegisterOnBagItemChanged(self._bag_item_changed_bind_id)
  end
  if nil ~= self.PeriodicCountLimitModule then
    self.PeriodicCountLimitModule:UnRegisterCountChangedDelegate(self._limit_count_changed_bind_id)
  end
  if nil ~= self.ItemComposeModule then
    self.ItemComposeModule:UnRegisterRecipeUnlockDelegate(self._recipe_unlock_bind_id)
    self.ItemComposeModule:UnRegisterComposeResultDelegate(self._compose_result_bind_id)
  end
  self.InitializeItemComposeDisplayEvent:UnBind()
end

function s_CSM_ICUI_DisplayData:BindInitializeItemComposeDisplayEvent(LuaObject, CallBack)
  self.InitializeItemComposeDisplayEvent:Bind(LuaObject, CallBack)
end

function s_CSM_ICUI_DisplayData:UnBindInitializeItemComposeDisplayEvent()
  self.InitializeItemComposeDisplayEvent:UnBind()
end

function s_CSM_ICUI_DisplayData:GetContext()
  return self._context
end

function s_CSM_ICUI_DisplayData:InitContextByTab(item_compose_type, recipe_group)
  local type_data = self:GetTabData(item_compose_type)
  if nil == type_data then
    return nil
  end
  self._context = self.ItemComposeDisplayContextClass.New()
  self:SetCurrentTabData(type_data, recipe_group)
  return self._context
end

function s_CSM_ICUI_DisplayData:InitContextByRecipe(recipe_id)
  local recipe_data, group = self:GetRecipeData(recipe_id)
  if nil == recipe_data then
    return nil
  end
  self._context = self.ItemComposeDisplayContextClass.New()
  self:SetCurrentTabData(recipe_data.Owner, group, nil ~= recipe_data.OwnerSuit and recipe_data.OwnerSuit or recipe_data)
  return self._context
end

function s_CSM_ICUI_DisplayData:InitContextByDefault()
  self._context = self.ItemComposeDisplayContextClass.New()
  self:SetCurrentTabData(self._type_data_list[1])
  return self._context
end

function s_CSM_ICUI_DisplayData:GetTabDataList()
  return self._type_data_list
end

function s_CSM_ICUI_DisplayData:GetTabData(item_compose_type, try)
  for _, type_data in ipairs(self._type_data_list) do
    if type_data.ID == item_compose_type then
      return type_data
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_ICUI_DisplayData:GetTabData: ItemComposeTypeDisplayData not found by ItemComposeType = %s", tostring(item_compose_type))
  end
  return nil
end

function s_CSM_ICUI_DisplayData:GetCurrentTabData()
  return self._context ~= nil and self._context.Type or nil
end

function s_CSM_ICUI_DisplayData:SetCurrentTabData(type_data, group_current, recipe_data)
  if self._context == nil then
    return
  end
  if nil == type_data then
    return
  end
  self._context:SetType(type_data, self:FillRecipeGroup(type_data, self._context.RecipeGroup), group_current, recipe_data)
  _SP.SPUtil.ResetTable(self._context.CanComposeCache)
  self.InitializeItemComposeDisplayEvent:ExecuteIfBind(group_current, recipe_data and recipe_data.ID or nil)
end

function s_CSM_ICUI_DisplayData:GetRecipeData(recipe_id, try)
  for _, type_data in ipairs(self._type_data_list) do
    local recipe_data, group = type_data:GetRecipeData(recipe_id, true)
    if nil ~= recipe_data then
      return recipe_data, group
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_ICUI_DisplayData:GetRecipeData: Recipe data not found by ID = %s", recipe_id)
  end
  return nil, nil
end

function s_CSM_ICUI_DisplayData:GetCurrentRecipeData()
  return self._context ~= nil and self._context.RecipeCurrent or nil
end

function s_CSM_ICUI_DisplayData:SetCurrentRecipeData(recipe_data)
  if self._context == nil then
    return
  end
  if nil == recipe_data then
    return
  end
  self._context:SetRecipeData(recipe_data)
end

function s_CSM_ICUI_DisplayData:GetCurrentComposeCount()
  return self._context ~= nil and self._context.ComposeCount or 0
end

function s_CSM_ICUI_DisplayData:SetCurrentComposeCount(compose_count)
  if self._context == nil then
    return
  end
  self._context = math.max(compose_count, 0)
end

function s_CSM_ICUI_DisplayData:GetCurrentCostItemMap()
  return self._context ~= nil and self._context.CostItemMap or nil
end

function s_CSM_ICUI_DisplayData:SetCurrentComposeCount(cost_item_map)
  if self._context == nil then
    return
  end
  self._context.CostItemMap = cost_item_map
end

function s_CSM_ICUI_DisplayData:IsRecipeUnlock(recipe_id)
  local unlock_state = false
  if self.ItemComposeModule == nil then
    return unlock_state
  end
  if nil ~= self._context then
    if nil ~= self._context.RecipeUnlockCache[recipe_id] then
      unlock_state = self._context.RecipeUnlockCache[recipe_id]
    else
      unlock_state = self.ItemComposeModule:IsRecipeUnlock(recipe_id)
      self._context.RecipeUnlockCache[recipe_id] = unlock_state
    end
  else
    unlock_state = self.ItemComposeModule:IsRecipeUnlock(recipe_id)
  end
  return unlock_state
end

function s_CSM_ICUI_DisplayData:GetItemCount(item_id)
  local count = 0
  if self.PlayerDetailDataModule == nil then
    return count
  end
  if nil ~= self._context then
    if nil ~= self._context.ItemCountCache[item_id] then
      count = self._context.ItemCountCache[item_id]
    else
      count = self.PlayerDetailDataModule:GetItemCount(item_id)
      self._context.ItemCountCache[item_id] = count
    end
  else
    count = self.PlayerDetailDataModule:GetItemCount(item_id)
  end
  return count
end

function s_CSM_ICUI_DisplayData:GetLimitCount(limit_group_id)
  local remain_count, max_count = 0, 0
  if self.PeriodicCountLimitModule == nil then
    return remain_count, max_count
  end
  if nil ~= self._context then
    if nil ~= self._context.LimitCountRemainCache[limit_group_id] and nil ~= self._context.LimitCountMaxCache[limit_group_id] then
      remain_count = self._context.LimitCountRemainCache[limit_group_id]
      max_count = self._context.LimitCountMaxCache[limit_group_id]
    else
      max_count = self.PeriodicCountLimitModule:GetMaxCount(limit_group_id)
      remain_count = math.max(max_count - self.PeriodicCountLimitModule:GetCurrentCount(limit_group_id), 0)
      self._context.LimitCountMaxCache[limit_group_id] = max_count
      self._context.LimitCountRemainCache[limit_group_id] = remain_count
    end
  else
    max_count = self.PeriodicCountLimitModule:GetMaxCount(limit_group_id)
    remain_count = math.max(max_count - self.PeriodicCountLimitModule:GetCurrentCount(limit_group_id), 0)
  end
  return remain_count, max_count
end

function s_CSM_ICUI_DisplayData:IsRecipeCanCompose(recipe_data)
  if nil == recipe_data then
    return false
  end
  if nil ~= self._context then
    local can_compose = self._context.CanComposeCache[recipe_data.ID]
    if nil ~= can_compose then
      return can_compose
    end
    if self._context.MoneyCountCache < recipe_data.MoneyCount then
      self._context.CanComposeCache[recipe_data.ID] = false
      return false
    end
  elseif _SP.NetWork:GetMoneyAmount(_SP.DataManager.DataEnumTypeConfig.MoneyType.Coins) < recipe_data.MoneyCount then
    return false
  end
  if not self:IsRecipeUnlock(recipe_data.ID) then
    if nil ~= self._context then
      self._context.CanComposeCache[recipe_data.ID] = false
    end
    return false
  end
  if nil ~= recipe_data.LimitGroupID then
    local remain_count = self:GetLimitCount(recipe_data.LimitGroupID)
    if remain_count < 1 then
      if nil ~= self._context then
        self._context.CanComposeCache[recipe_data.ID] = false
      end
      return false
    end
  end
  for _, cost_data in pairs(recipe_data.CostList) do
    local count = 0
    for _, cost_item_data in pairs(cost_data.CostItemData) do
      count = count + self:GetItemCount(cost_item_data.ID)
    end
    if count < cost_data.CostTotalCount then
      if nil ~= self._context then
        self._context.CanComposeCache[recipe_data.ID] = false
      end
      return false
    end
  end
  if nil ~= self._context then
    self._context.CanComposeCache[recipe_data.ID] = true
  end
  return true
end

function s_CSM_ICUI_DisplayData.RecipeDataSorter(left, right)
  local self = s_CSM_ICUI_DisplayData.Instance
  local is_unlock_left = self:IsRecipeUnlock(left.ID)
  local is_unlock_right = self:IsRecipeUnlock(right.ID)
  if is_unlock_left ~= is_unlock_right then
    return is_unlock_left
  end
  local can_compose_left = self:IsRecipeCanCompose(left)
  local can_compose_right = self:IsRecipeCanCompose(right)
  if can_compose_left ~= can_compose_right then
    return can_compose_left
  end
  return left.ResultItemID > right.ResultItemID
end

function s_CSM_ICUI_DisplayData:FillRecipeGroup(type_data, out_recipe_group)
  if nil == type_data then
    return out_recipe_group
  end
  if type(out_recipe_group) ~= "table" then
    out_recipe_group = self.ParentSubModule:BorrowTempTable()
  else
    for _, recipe_data_list in pairs(out_recipe_group) do
      self.ParentSubModule:ReturnTempTable(recipe_data_list)
    end
    _SP.SPUtil.ResetTable(out_recipe_group)
  end
  for group, recipe_data_list in pairs(type_data.RecipeGroup) do
    local filtered_recipe_data_list
    for _, recipe_data in ipairs(recipe_data_list) do
      if not recipe_data.LockHidden or self:IsRecipeUnlock(recipe_data.ID) then
        if nil == filtered_recipe_data_list then
          filtered_recipe_data_list = self.ParentSubModule:BorrowTempTable()
        end
        filtered_recipe_data_list[#filtered_recipe_data_list + 1] = recipe_data
      end
    end
    if nil ~= filtered_recipe_data_list then
      table.sort(filtered_recipe_data_list, s_CSM_ICUI_DisplayData.RecipeDataSorter)
      out_recipe_group[group] = filtered_recipe_data_list
    end
  end
  return out_recipe_group
end

function s_CSM_ICUI_DisplayData:OnMoneyCountChanged(money_current, money_before, money_type)
  if self._context == nil then
    return
  end
  self._context.MoneyCountCache = money_current
end

function s_CSM_ICUI_DisplayData:OnBagItemChanged(changed_item_data_list)
  if self.PlayerDetailDataModule == nil then
    return
  end
  if nil == self._context then
    return
  end
  for _, changed_item_data in ipairs(changed_item_data_list) do
    if nil ~= self._context.ItemCountCache[changed_item_data.item_id] then
      self._context.ItemCountCache[changed_item_data.item_id] = self.PlayerDetailDataModule:GetItemCount(changed_item_data.item_id)
    end
  end
end

function s_CSM_ICUI_DisplayData:OnLimitCountChanged(changed_map)
  if self.PeriodicCountLimitModule == nil then
    return
  end
  if nil == self._context then
    return
  end
  for limit_group_id, current_count in pairs(changed_map) do
    local max_count = self._context.LimitCountMaxCache[limit_group_id]
    if nil ~= max_count then
      self._context.LimitCountRemainCache[limit_group_id] = math.max(max_count - current_count, 0)
    end
  end
end

function s_CSM_ICUI_DisplayData:OnRecipeUnlock(recipe_id)
  if self._context == nil then
    return
  end
  self._context.RecipeUnlockCache[recipe_id] = true
end

function s_CSM_ICUI_DisplayData:OnComposeResult(result, recipe_id, result_item_list)
  if self._recipe_execute_flow:IsCurrentStep("RequestCompose") then
    self._recipe_execute_flow:AppendCustomArguments(result, recipe_id, result_item_list)
    self._recipe_execute_flow:OnStepFinish("RequestCompose")
  else
  end
end

function s_CSM_ICUI_DisplayData:ExecuteRecipeShortcutFlow(recipe_group, index_from, index_to)
  if self._recipe_shortcut_flow:IsRunning() then
    return false
  end
  if self._context == nil then
    return false
  end
  return self._recipe_shortcut_flow:Execute(recipe_group, index_from, index_to)
end

function s_CSM_ICUI_DisplayData:RecipeShortcutFlow_PlayAnimation(flow, step_name, action_name, recipe_group, index_from, index_to)
end

function s_CSM_ICUI_DisplayData:RecipeShortcutFlow_UpdateCurrentRecipe(flow, step_name, action_name, recipe_group, index_from, index_to)
  self:SetCurrentRecipeData(recipe_group[index_to])
  flow:OnStepActionFinish(step_name, action_name)
end

function s_CSM_ICUI_DisplayData:ExecuteRecipeExecuteFlow()
  if self._recipe_execute_flow:IsRunning() then
    return false
  end
  if self.ItemComposeModule == nil then
    return false
  end
  if nil == self._context then
    return false
  end
  if nil == self._context.RecipeCurrent then
    return false
  end
  if self._context.ComposeCount < 1 then
    return false
  end
  return self._recipe_execute_flow:Execute()
end

function s_CSM_ICUI_DisplayData:RecipeExecuteFlow_RequestCompose(flow, step_name, action_name)
  if self.ItemComposeModule == nil then
    flow:OnFlowFinish()
    return
  end
  if nil == self._context then
    flow:OnFlowFinish()
    return
  end
  if nil == self._context.RecipeCurrent then
    _SP.Logger.LogWarn("s_CSM_ICUI_DisplayData:RecipeExecuteFlow_RequestCompose: No recipe found currently !")
    flow:OnFlowFinish()
    return
  end
  local cost_list = {}
  for cost_id, cost_item_list in pairs(self._context.CostItemMap) do
    local cost_data = {}
    cost_data.consume_id = cost_id
    local items = {}
    cost_data.items = items
    for _, cost_item in pairs(cost_item_list) do
      local item = {}
      item.item_id = cost_item.item_id
      item.count = cost_item.count
      items[#items + 1] = item
    end
    cost_list[#cost_list + 1] = cost_data
  end
  self.ItemComposeModule:Request_Compose(self._context.RecipeCurrent.ID, self._context.ComposeCount, cost_list)
end

function s_CSM_ICUI_DisplayData:RecipeExecuteFlow_ShowComposeResult(flow, step_name, action_name, result, recipe_id, result_item_list)
  if 0 ~= result then
    flow:OnFlowFinish()
    return
  end
  if #result_item_list > 0 then
    local item_popup_parameters = {}
    for _, item_data in ipairs(result_item_list) do
      if item_data.count > 0 then
        item_popup_parameters[#item_popup_parameters + 1] = {
          id = item_data.item_id,
          num = item_data.count
        }
      end
    end
    _SP.SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", item_popup_parameters, "ObtainItemsUI")
  end
  flow:OnStepActionFinish(step_name, action_name)
end

return s_CSM_ICUI_DisplayData

local SM_Common_ItemComposeUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_ItemComposeUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ItemComposeUI/SMC_Common_ItemComposeUI"):New()
SM_Common_ItemComposeUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ItemComposeUI/SL_Common_ItemComposeUI"):New()

function SM_Common_ItemComposeUI:OnConstruct(MainModuleConfig)
  self.ItemComposeSystem = self:GetSubModuleSystem("ItemCompose")
end

function SM_Common_ItemComposeUI:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ItemComposeUI,
    WidgetName = "UMG_ItemCompose"
  })
end

function SM_Common_ItemComposeUI:OnUnInitialize()
end

function SM_Common_ItemComposeUI:NeedAutoTickSystem()
  return true
end

function SM_Common_ItemComposeUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local recipe_id
  if Params.SwitcherParams ~= nil then
    recipe_id = Params.SwitcherParams.recipe_id
  elseif nil ~= Params.ActiveParams.ItemComposeUI then
    recipe_id = Params.ActiveParams.ItemComposeUI.RecipeID
  elseif nil ~= Params.ActiveParams.SystemJump and nil ~= Params.ActiveParams.SystemJump.IntArgs then
    recipe_id = Params.ActiveParams.SystemJump.IntArgs[2]
  end
  self.ItemComposeSystem:OpenItemComposeWidget(recipe_id)
end

function SM_Common_ItemComposeUI:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
  if Reason ~= _SP.SystemFunctionController.Config.UpdateReason.Active then
    return
  end
  local recipe_id
  if Params.ActiveParams.ItemComposeUI ~= nil then
    recipe_id = Params.ActiveParams.ItemComposeUI.RecipeID
  elseif nil ~= Params.ActiveParams.SystemJump and nil ~= Params.ActiveParams.SystemJump.IntArgs then
    recipe_id = Params.ActiveParams.SystemJump.IntArgs[2]
  end
  self.ItemComposeSystem:OpenItemComposeWidget(recipe_id)
end

function SM_Common_ItemComposeUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.HandleProxy ~= nil and self.HandleProxy:IsSwitcherParamsValuable() then
    self.HandleProxy:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.ItemComposeUI, {
      recipe_id = self.ItemComposeSystem:GetNowShowRecipeID()
    })
  end
  self:CloseWidget("UMG_ItemCompose")
end

function SM_Common_ItemComposeUI:TryExitSystem()
  if self.HandleProxy == nil then
    return
  end
  self.HandleProxy:TryExitSystem()
end

return SM_Common_ItemComposeUI

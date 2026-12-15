local SM_Common_ItemCompose = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ItemCompose.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ItemCompose/SMC_Common_ItemCompose"):New()
SM_Common_ItemCompose.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ItemCompose/SL_Common_ItemCompose"):New()

function SM_Common_ItemCompose:OnConstruct(MainModuleConfig)
  self.TempTablePool = require("Util/BusinessUtil/TempTablePool").New("ItemCompose")
  self.RecipeDataSystem = self:GetSubModuleSystem("RecipeData")
end

function SM_Common_ItemCompose:OnInitialize(MainModuleConfig)
end

function SM_Common_ItemCompose:OnUnInitialize()
  self.TempTablePool:Clear(not self:GetEnableDebug())
end

function SM_Common_ItemCompose:Request_Compose(recipe_id, compose_count, cost_list, local_resp)
  return self.RecipeDataSystem:Request_Compose(recipe_id, compose_count, cost_list, local_resp)
end

function SM_Common_ItemCompose:GetRecipeTable(try)
  return self.RecipeDataSystem:GetRecipeTable(try)
end

function SM_Common_ItemCompose:GetRecipeConfig(recipe_id, try)
  return self.RecipeDataSystem:GetRecipeConfig(recipe_id, try)
end

function SM_Common_ItemCompose:GetCostTable(try)
  return self.RecipeDataSystem:GetCostTable(try)
end

function SM_Common_ItemCompose:GetCostConfig(cost_id, try)
  return self.RecipeDataSystem:GetCostConfig(cost_id, try)
end

function SM_Common_ItemCompose:GetRecipeUnlockMap()
  return self.RecipeDataSystem:GetRecipeUnlockMap()
end

function SM_Common_ItemCompose:IsRecipeUnlock(recipe_id)
  return self.RecipeDataSystem:IsRecipeUnlock(recipe_id)
end

function SM_Common_ItemCompose:RegisterRecipeUnlockDelegate(lua_object, callback, ...)
  return self.RecipeDataSystem:RegisterRecipeUnlockDelegate(lua_object, callback, ...)
end

function SM_Common_ItemCompose:UnRegisterRecipeUnlockDelegate(bind_id)
  self.RecipeDataSystem:UnRegisterRecipeUnlockDelegate(bind_id)
end

function SM_Common_ItemCompose:RegisterComposeResultDelegate(lua_object, callback, ...)
  return self.RecipeDataSystem:RegisterComposeResultDelegate(lua_object, callback, ...)
end

function SM_Common_ItemCompose:UnRegisterComposeResultDelegate(bind_id)
  self.RecipeDataSystem:UnRegisterComposeResultDelegate(bind_id)
end

function SM_Common_ItemCompose:BorrowTempTable(no_log)
  return self.TempTablePool:BorrowTempTable(not self:GetEnableDebug() or no_log)
end

function SM_Common_ItemCompose:ReturnTempTable(temp_table, no_log)
  self.TempTablePool:ReturnTempTable(temp_table, not self:GetEnableDebug() or no_log)
end

function SM_Common_ItemCompose:OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogError("%s: %s", type(error_text) == "string" and error_text or "OnProtocolErrorCode", _SP.NetWork:GetErrorMessage(error_code))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(error_code)
  end
end

return SM_Common_ItemCompose

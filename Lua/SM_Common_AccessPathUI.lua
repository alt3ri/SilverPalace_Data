local SM_Common_AccessPathUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_AccessPathUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AccessPathUI/SMC_Common_AccessPathUI"):New()
SM_Common_AccessPathUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AccessPathUI/SL_Common_AccessPathUI"):New()

function SM_Common_AccessPathUI:OnInitialize(MainModuleConfig)
  self.AccessPathModule = self:GetOtherSubModule("AccessPath")
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.AccessPathUI,
    WidgetName = "UMG_AccessPath_Popup"
  })
end

function SM_Common_AccessPathUI:OnUnInitialize()
end

function SM_Common_AccessPathUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local access_path_param_list
  local params = Params.ActiveParams.AccessPathUI
  if nil ~= params then
    if params.ItemID then
      local item_ui_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, params.ItemID)
      if nil ~= item_ui_cfg then
        access_path_param_list = item_ui_cfg.AccessPathIDs
      end
    else
      access_path_param_list = params.AccessPathParamList or params.IntArgs
    end
  end
  if nil == self.AccessPathModule or not access_path_param_list then
    self.HandleProxy:OnSystemFunctionActiveFinish()
    return
  end
  local access_path_data_list = self.AccessPathModule:BuildAccessPathDataList(access_path_param_list)
  local Controller = self.ViewModel:GetWidgetLuaObject("UMG_AccessPath_Popup")
  if nil ~= Controller then
    Controller:InitData(access_path_data_list)
    self.ViewModel:OpenWidget("UMG_AccessPath_Popup")
  end
end

function SM_Common_AccessPathUI:TryExitSystem()
  return self.HandleProxy:TryExitSystem()
end

return SM_Common_AccessPathUI

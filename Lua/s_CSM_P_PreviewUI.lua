local s_CSM_P_PreviewUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_PreviewUI:OnConstruct()
end

function s_CSM_P_PreviewUI:OnInitialize()
  self._handle_proxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ProfilePreviewUI,
    WidgetName = "UMG_Profile_EditPreview"
  })
end

function s_CSM_P_PreviewUI:OnUnInitialize()
end

function s_CSM_P_PreviewUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local preview_params = Params.ActiveParams.ProfilePreviewUI
  self._item_id = nil ~= preview_params and preview_params.ItemID or nil
  if not self:_BuildPreviewProfileData() then
    self._handle_proxy:OnSystemFunctionActiveFinish()
    self:TryExitSystem()
    return
  end
  s_CSM_P_PreviewUI.Super.OnSystemFunctionActive(self, Params, SystemFunctionType)
end

function s_CSM_P_PreviewUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self._item_id = nil
  s_CSM_P_PreviewUI.Super.OnSystemFunctionDeActive(self, Params, SystemFunctionType)
end

function s_CSM_P_PreviewUI:TryExitSystem()
  return self._handle_proxy:TryExitSystem(self._handle_proxy.SwitchHandle.Context.DeActiveReason, self._handle_proxy.SwitchHandle.Context.DeActiveParams)
end

function s_CSM_P_PreviewUI:_BuildPreviewProfileData()
  local item_cfg = self:GetItemConfig()
  if nil == item_cfg or nil == item_cfg.Param or nil == item_cfg.Param[1] then
    return false
  end
  local profile_data = self.ParentSubModule.Socialization:GetPlayerProfileCopy()
  local use_type = item_cfg.UseType
  local id = item_cfg.Param[1]
  local UseEffectType = _SP.DataManager.DataEnumTypeConfig.UseEffectType
  if use_type == UseEffectType.AddHeadIcon then
    profile_data.HeadIconID = id
  elseif use_type == UseEffectType.AddHeadFrame then
    profile_data.HeadFrameID = id
  elseif use_type == UseEffectType.AddTitle then
    profile_data.TitleID = id
  elseif use_type == UseEffectType.AddProfileDecoration then
    profile_data.DecorationID = id
  else
    return false
  end
  self._profile_data = profile_data
  return true
end

function s_CSM_P_PreviewUI:GetItemID()
  return self._item_id
end

function s_CSM_P_PreviewUI:GetItemConfig()
  local item_cfg = self._item_id ~= nil and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, self._item_id) or nil
  if nil == item_cfg then
    _SP.Logger.LogWarn("P_ItemTable row not found by ID = %s", tostring(self._item_id))
  end
  return item_cfg
end

function s_CSM_P_PreviewUI:GetItemUIConfig()
  local item_ui_cfg = self._item_id ~= nil and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, self._item_id) or nil
  if nil == item_ui_cfg then
    _SP.Logger.LogWarn("C_ItemUITable row not found by ID = %s", tostring(self._item_id))
  end
  return item_ui_cfg
end

function s_CSM_P_PreviewUI:GetProfileData()
  return self._profile_data
end

function s_CSM_P_PreviewUI:GetTabKey()
  local item_cfg = self:GetItemConfig()
  if nil == item_cfg then
    return nil
  end
  local UseEffectType = _SP.DataManager.DataEnumTypeConfig.UseEffectType
  local use_type = item_cfg.UseType
  if use_type == UseEffectType.AddHeadIcon then
    return "HeadIcon"
  elseif use_type == UseEffectType.AddHeadFrame then
    return "HeadFrame"
  elseif use_type == UseEffectType.AddTitle then
    return "Title"
  elseif use_type == UseEffectType.AddProfileDecoration then
    return "Decoration"
  end
  return nil
end

function s_CSM_P_PreviewUI:GetPreviewTabConfig()
  local TabKey = self:GetTabKey()
  if nil == TabKey then
    return nil
  end
  local EditTabList = self.ParentSubModule.SubModuleConfig.EditTabList
  if type(EditTabList) ~= "table" then
    return nil
  end
  for _, TabConfig in ipairs(EditTabList) do
    if TabConfig and TabConfig.TabKey == TabKey then
      return TabConfig
    end
  end
  return nil
end

function s_CSM_P_PreviewUI:GetPreviewElementID()
  local item_cfg = self:GetItemConfig()
  if nil == item_cfg or nil == item_cfg.Param then
    return nil
  end
  return item_cfg.Param[1]
end

function s_CSM_P_PreviewUI:GetPreviewElementRow()
  local TabConfig = self:GetPreviewTabConfig()
  if nil == TabConfig or nil == TabConfig.TableType then
    return nil
  end
  local element_id = self:GetPreviewElementID()
  if nil == element_id then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(TabConfig.TableType, element_id)
end

return s_CSM_P_PreviewUI

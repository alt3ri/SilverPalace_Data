local s_CSM_VehicleSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_VehicleSystem:OnConstruct()
end

function s_CSM_VehicleSystem:OnInitialize()
  self.SysControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.VehicleUI)
  if self.SysControlHandle then
    self.SysControlHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFuncActive)
    self.SysControlHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFuncDeActive)
    self.SysControlHandle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
  end
  self.VehicleModule = self:GetOtherSubModule("Vehicle")
  self:_InitializeData()
end

function s_CSM_VehicleSystem:_InitializeData()
  self.bSingleItemPreview = false
  self._vehicle_table = {}
  self._current_index = nil
  self.SkinItemIndex = nil
  self.SwitcherHandle = nil
  self.bVehicleSequencePreloaded = false
  self._track_source = nil
end

function s_CSM_VehicleSystem:OnUnInitialize()
  self.bSingleItemPreview = false
  self:_ReleaseVehicleSequence()
  if self.SysControlHandle then
    self.SysControlHandle:UnRegisterOnSystemFunctionActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionDeActive()
    self.SysControlHandle:UnRegisterOnSystemFunctionLoad()
    self.SysControlHandle = nil
  end
  self._vehicle_table = {}
  self._current_index = nil
  self.SkinItemIndex = nil
  self.SwitcherHandle = nil
  self._track_source = nil
end

function s_CSM_VehicleSystem:OnSystemFuncActive(Params, SystemFunctionType)
  Params = Params or {}
  self.SwitcherHandle = Params.SwitcherHandle
  if not Params.ActiveParams then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:OnSystemFunctionActive: Params is nil")
  end
  if Params.SwitcherParams ~= nil then
    self.SkinItemIndex = Params.SwitcherParams.SkinItemIndex
    self._current_index = Params.SwitcherParams.CurrentTabIndex
  end
  if self:Parse(Params.ActiveParams) then
    local main_frame = self:GetMainFrameController()
    if not main_frame then
      _SP.Logger.LogWarn("s_CSM_VehicleSystem:OnSystemFunctionActive: main_frame is nil")
      return
    end
    local OpenReason = Params.ActiveParams.VehicleUI and Params.ActiveParams.VehicleUI.OpenReason or 1
    if Params.ActiveParams.VehicleUI and Params.ActiveParams.VehicleUI.IntArgs then
      OpenReason = Params.ActiveParams.VehicleUI.IntArgs[1] or 1
    end
    if self.bSingleItemPreview then
      OpenReason = _SP.DataManager.DataEnumTypeConfig.VehicleOpenReason.Skin
    end
    local TrackConfig = self.VehicleModule and self.VehicleModule.SubModuleConfig.MountTrackConfig
    local DefaultSource = TrackConfig and TrackConfig.Source.MainMenuDetective
    self._track_source = TrackConfig and (TrackConfig.SourceByOpenReason[tonumber(OpenReason)] or DefaultSource) or DefaultSource
    main_frame:LoadData(OpenReason)
    self.ParentSubModule:OpenWidget(self:GetMainFrameWidgetName())
    if self.VehicleModule and self.bVehicleSequencePreloaded then
      self.VehicleModule:OpenVehicleSequence()
    end
    if self.bSingleItemPreview then
      self:SwitchTab(1)
    end
  else
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:OnSystemFunctionActive: Parse params failed !")
    self:TryExitSystem()
  end
end

function s_CSM_VehicleSystem:OnSystemFuncDeActive(Params, SystemFunctionType)
  if not self.bSingleItemPreview and self.SwitcherHandle ~= nil and self.SwitcherHandle:IsSwitcherParamsValuable() then
    local tab_data = self.ParentSubModule.TabManager:GetCurrentTab()
    if nil ~= tab_data then
      local content_module = tab_data.ContentModule
      if nil ~= content_module and nil ~= content_module.GetTabSwitchParams then
        self.SwitcherHandle:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.VehicleUI, {
          SkinItemIndex = content_module:GetTabSwitchParams(),
          CurrentTabIndex = self._current_index
        })
      end
    end
  end
  if nil ~= self.SysControlHandle then
    self.SysControlHandle:OnSystemFunctionDeActiveFinish()
  end
end

function s_CSM_VehicleSystem:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  if not self.VehicleModule then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:OnSystemFunctionLoad - VehicleModule is nil")
    self:TryExitSystem()
    return
  end
  local bVehicleDataReady = self.VehicleModule:IsVehicleDataReady()
  if not bVehicleDataReady then
    _SP.Logger.LogWarn("SM_Common_AbyssEntranceUI:OnSystemFunctionLoad - bVehicleDataReady is not ready")
    self:TryExitSystem()
    return
  end
  self.VehicleModule:InitHorseShow()
  self.bVehicleSequencePreloaded = self.VehicleModule:PreloadVehicleSequence(WaitingList) == true
end

function s_CSM_VehicleSystem:_ReleaseVehicleSequence()
  if not self.bVehicleSequencePreloaded or not self.VehicleModule then
    return
  end
  if self.VehicleModule:UnloadVehicleSequence() then
    self.bVehicleSequencePreloaded = false
  end
end

function s_CSM_VehicleSystem:GetItemPreviewSkinData(ItemID)
  if type(ItemID) ~= "number" or ItemID <= 0 or 0 ~= ItemID % 1 then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:GetItemPreviewSkinData invalid ItemID=%s", tostring(ItemID))
    return nil
  end
  local ItemData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemID)
  local SkinID = ItemData and type(ItemData.Param) == "table" and tonumber(ItemData.Param[1]) or nil
  if type(SkinID) ~= "number" or SkinID <= 0 or 0 ~= SkinID % 1 then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:GetItemPreviewSkinData invalid Param, ItemID=%s", tostring(ItemID))
    return nil
  end
  local SkinData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable, SkinID)
  local VehicleData = SkinData and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleTable, SkinData.VehicleType) or nil
  if nil == SkinData or nil == VehicleData then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:GetItemPreviewSkinData missing config, ItemID=%s SkinID=%s", tostring(ItemID), tostring(SkinID))
    return nil
  end
  return SkinData
end

function s_CSM_VehicleSystem:OpenItemPreview(ItemID)
  if self:GetItemPreviewSkinData(ItemID) == nil then
    return false
  end
  local Handle = _SP.SystemFunctionController:SwitchGroupByUserOperation("VehicleUI", {
    OpenReason = _SP.DataManager.DataEnumTypeConfig.VehicleOpenReason.Skin,
    bSingleItemPreview = true,
    ItemID = ItemID
  }, "VehicleUI")
  return nil ~= Handle
end

function s_CSM_VehicleSystem:IsSingleItemPreview()
  return self.bSingleItemPreview == true
end

function s_CSM_VehicleSystem:Parse(params)
  if self.bSingleItemPreview then
    self._current_index = nil
    self.SkinItemIndex = nil
  end
  self.bSingleItemPreview = false
  params = params and params.VehicleUI or params
  if nil == params then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:Parse: params is nil")
    return false
  end
  local TabID = params.TabID or 3
  if params.IntArgs then
    TabID = params.IntArgs[2] or 3
  end
  local PreviewSkinData
  if params.bSingleItemPreview == true then
    PreviewSkinData = self:GetItemPreviewSkinData(params.ItemID)
    if nil == PreviewSkinData then
      return false
    end
    self.bSingleItemPreview = true
    TabID = self.ParentSubModule.SubModuleConfig.ItemPreviewTabID
    self._current_index = nil
    self.SkinItemIndex = nil
  end
  self._vehicle_table = self:GetVehicleTabTableByTabID(TabID)
  if not self._vehicle_table or #self._vehicle_table <= 0 then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:Parse: _vehicle_table Length <= 0")
    return false
  end
  if self.bSingleItemPreview then
    local PreviewTabs = {}
    for _, TabData in ipairs(self._vehicle_table) do
      if TabData.ID == TabID and TabData.TabName == "HorseSkinUI" then
        PreviewTabs[#PreviewTabs + 1] = TabData
      end
    end
    self._vehicle_table = PreviewTabs
    if 1 ~= #PreviewTabs then
      _SP.Logger.LogWarn("s_CSM_VehicleSystem:Parse item preview skin tab config is invalid")
      return false
    end
  end
  local TabManager = self.ParentSubModule.TabManager
  if not TabManager then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:Parse TabManager is nil")
    return false
  end
  for index, v in ipairs(self._vehicle_table) do
    if TabID == v.ID then
      self._current_index = self._current_index or index
    end
    if nil ~= v.SubModuleName then
      local Data = {}
      _SP.CopyTable(v, Data)
      Data.VehicleType = params.VehicleType or 1001
      Data.VehicleSkinID = params.VehicleSkinID
      Data.bSingleItemPreview = self.bSingleItemPreview
      if nil ~= PreviewSkinData then
        Data.VehicleType = PreviewSkinData.VehicleType
        Data.VehicleSkinID = PreviewSkinData.ID
      end
      if nil ~= TabManager:GetTabContent(v.TabName, true) then
        TabManager:SetTabCustomData(v.TabName, Data)
        TabManager:SetTabEnable(v.TabName, true)
      else
        TabManager:RegisterTabContent(v.TabName, v.SubModuleName, Data)
      end
      if v.TabName == "HorseSkinUI" then
        self:InitSkinTabRedDotUI(v.SortWeight, Data.VehicleType)
      end
    end
  end
  if self.bSingleItemPreview then
    for _, TabData in ipairs(TabManager:GetTabContentList()) do
      if "HorseSkinUI" ~= TabData.Name then
        TabManager:SetTabEnable(TabData.Name, false)
      end
    end
  end
  return true
end

function s_CSM_VehicleSystem:InitSkinTabRedDotUI(TabIndex, VehicleType)
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:InitSkinTabRedDotUI: RedDotUIModule is nil")
    return
  end
  local skinTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable)
  if nil == skinTable then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:InitSkinTabRedDotUI: P_VehicleSkinTable is nil")
    return
  end
  for _, row in pairs(skinTable) do
    if row.VehicleType == VehicleType then
      RedDotUIModule:AddMultiLayerDynamicRedDotNode({
        {
          RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Vehicle_Tab_New,
          DynamicId = TabIndex
        },
        {
          RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Vehicle_Skin_New,
          DynamicId = row.ID
        }
      })
    end
  end
end

function s_CSM_VehicleSystem:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  else
    _SP.Logger.LogError("s_CSM_VehicleSystem:TryExitSystem: self.SwitcherHandle is nil !")
  end
end

function s_CSM_VehicleSystem:GetSkinItemIndex()
  return self.SkinItemIndex
end

function s_CSM_VehicleSystem:ClearSkinItemIndex()
  self.SkinItemIndex = nil
end

function s_CSM_VehicleSystem:GetVehicleTabTableByTabID(TabID)
  if not TabID then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:GetVehicleTabTableByType: TypeID is nil")
    return
  end
  local _vehicle_table = {}
  local tablerow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_VehicleUITable, TabID)
  if nil == tablerow then
    _SP.Logger.LogCfgError("C_VehicleTabTable", nil, nil, "s_CSM_VehicleSystem:GetVehicleTabTableByType: C_VehicleUITable not found By TabID!")
    return
  end
  local ApplicableUIID = tablerow.ApplicableUI
  if nil == ApplicableUIID then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:GetVehicleTabTableByType: ApplicableUIID is nil")
    return
  end
  local targettable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_VehicleUITable)
  if nil == targettable then
    _SP.Logger.LogCfgError("C_VehicleTabTable", nil, nil, "s_CSM_VehicleSystem:GetVehicleTabTableByType: C_VehicleUITable not found !")
  end
  for _, v in pairs(targettable) do
    if v.ApplicableUI == ApplicableUIID and 0 ~= v.SortWeight then
      table.insert(_vehicle_table, v)
    end
  end
  _SP.SPUtil.SortByField(_vehicle_table, "SortWeight", true)
  return _vehicle_table
end

function s_CSM_VehicleSystem:GetVehicleConfig()
  return self._vehicle_table
end

function s_CSM_VehicleSystem:GetVehicleConfigByTabIndex(Index)
  return self._vehicle_table[Index]
end

function s_CSM_VehicleSystem:GetCurTabIndex()
  return self._current_index
end

function s_CSM_VehicleSystem:GetTrackSource()
  local TrackConfig = self.VehicleModule and self.VehicleModule.SubModuleConfig.MountTrackConfig
  return self._track_source or TrackConfig and TrackConfig.Source.MainMenuDetective
end

function s_CSM_VehicleSystem:GetCurFeatureKey()
  local Index = self._current_index or 1
  local ID = self._vehicle_table[Index].GuideID
  if type(ID) ~= "number" or ID <= 0 then
    return nil
  end
  local C_FeatureInfoRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FeatureInfoTable, ID)
  if C_FeatureInfoRow then
    return C_FeatureInfoRow.FeatureKey or nil
  end
  return nil
end

function s_CSM_VehicleSystem:SwitchTab(TabIndex)
  if nil == TabIndex then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:SwitchTab: TabIndex is nil")
    return false
  end
  local tab_cfg = self:GetVehicleConfigByTabIndex(TabIndex)
  if nil == tab_cfg then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:SwitchTab: tab_cfg is nil")
    return false
  end
  if self.bSingleItemPreview and tab_cfg.TabName ~= "HorseSkinUI" then
    return false
  end
  local TabManager = self.ParentSubModule.TabManager
  if not TabManager then
    _SP.Logger.LogWarn("s_CSM_VehicleSystem:SwitchTab TabManager is nil")
    return false
  end
  if TabManager:SwitchTab(tab_cfg.TabName) then
    self._current_index = TabIndex
  else
    _SP.Logger.LogWarn(string.format("s_CSM_VehicleSystem:SwitchTab failed TabName=%s", tab_cfg.TabName))
    return false
  end
  return true
end

function s_CSM_VehicleSystem:GetMainFrameWidgetName()
  return "UMG_VehicleUI_Main"
end

function s_CSM_VehicleSystem:GetMainFrameController()
  return self.ParentSubModule.ViewModel:GetWidgetLuaObject(self:GetMainFrameWidgetName())
end

function s_CSM_VehicleSystem:RegisterMainFrameContent(controller)
  if nil == controller then
    _SP.Logger.LogError("s_CSM_VehicleSystem:RegisterMainFrameContent: Parameter controller is nil !")
    return false
  end
  local main_frame_controller = self:GetMainFrameController()
  if nil == main_frame_controller or nil == main_frame_controller.WidgetBP then
    _SP.Logger.LogError("s_CSM_VehicleSystem:RegisterMainFrameContent: Main frame controller not found !")
    return false
  end
  local slot_content_widget = main_frame_controller.WidgetBP.Slot_Content
  if nil == slot_content_widget then
    _SP.Logger.LogError("s_CSM_VehicleSystem:RegisterMainFrameContent: Slot_Content not found !")
    return false
  end
  if slot_content_widget:HasAnyChildren() then
    slot_content_widget:ClearChildren()
  end
  return _SP.UIUtil.AddChildToPanel(slot_content_widget, main_frame_controller.WidgetBP, main_frame_controller.ControllerID, controller.WidgetBP, controller.ControllerID)
end

function s_CSM_VehicleSystem:UnRegisterMainFrameContent(controller)
  if nil == controller then
    _SP.Logger.LogError("s_CSM_VehicleSystem:UnRegisterMainFrameContent: Parameter controller is nil !")
    return false
  end
  local main_frame_controller = self:GetMainFrameController()
  if nil == main_frame_controller or nil == main_frame_controller.WidgetBP then
    _SP.Logger.LogError("s_CSM_VehicleSystem:UnRegisterMainFrameContent: Main frame controller not found !")
    return false
  end
  local slot_content_widget = main_frame_controller.WidgetBP.Slot_Content
  if nil == slot_content_widget then
    _SP.Logger.LogError("s_CSM_VehicleSystem:UnRegisterMainFrameContent: Slot_Content not found !")
    return false
  end
  return _SP.UIUtil.RemoveChildFromPanel(slot_content_widget, controller.WidgetBP, controller.ControllerID)
end

function s_CSM_VehicleSystem:UpdateCurrency(CurrencyID)
  local main_frame = self:GetMainFrameController()
  if nil ~= main_frame and nil ~= main_frame.UpdateCurrencyList then
    main_frame:UpdateCurrencyList(CurrencyID)
  end
end

function s_CSM_VehicleSystem:PlayBGAnim(bPlay)
  local main_frame = self:GetMainFrameController()
  if nil ~= main_frame and nil ~= main_frame.PlayBGAnim then
    main_frame:PlayBGAnim(bPlay)
  end
end

function s_CSM_VehicleSystem:PlayBGScrollAnim(MoveX)
  local main_frame = self:GetMainFrameController()
  if nil ~= main_frame and nil ~= main_frame.PlayBGScrollAnim then
    main_frame:PlayBGScrollAnim(MoveX)
  end
end

function s_CSM_VehicleSystem:ChangeSkillBG(bShow)
  local main_frame = self:GetMainFrameController()
  if nil ~= main_frame and nil ~= main_frame.ChangeSkillBG then
    main_frame:ChangeSkillBG(bShow)
  end
end

function s_CSM_VehicleSystem:SetTabShortcutKeyEnable(bEnable)
  local main_frame = self:GetMainFrameController()
  if nil ~= main_frame and nil ~= main_frame.SetTabShortcutKeyEnable then
    main_frame:SetTabShortcutKeyEnable(bEnable)
  end
end

return s_CSM_VehicleSystem

local SM_Common_CompendiumUIMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CompendiumUIMain.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIMain/SMC_Common_CompendiumUIMain"):New()
SM_Common_CompendiumUIMain.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIMain/SL_Common_CompendiumUIMain"):New()
SM_Common_CompendiumUIMain.TrackActionName = "Compendium"

function SM_Common_CompendiumUIMain:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CompendiumUIMain,
    WidgetName = "UMG_CompendiumUI_Main"
  })
end

function SM_Common_CompendiumUIMain:OnUnInitialize()
end

function SM_Common_CompendiumUIMain:OnSystemFunctionActive(Params, SystemFunctionType)
  local CompendiumUIMainSystem = self:GetSubModuleSystem("CompendiumUIMainSystem")
  if CompendiumUIMainSystem then
    CompendiumUIMainSystem:SetSwitcherParams(Params.SwitcherParams)
    CompendiumUIMainSystem:BuildCompendiumType2Contents()
    local SwitcherParams = Params and Params.SwitcherParams or nil
    local bBackToMain = SwitcherParams and SwitcherParams.bBackToMain
    if not bBackToMain then
      self:TrackDataReport_Compendium_Enter()
    end
    self:OpenWidget("UMG_CompendiumUI_Main")
    local DeepLinkParams = not bBackToMain and Params.ActiveParams and Params.ActiveParams.CompendiumDeepLink
    local TargetCompendiumType = DeepLinkParams and DeepLinkParams.TargetCompendiumType
    local TargetSystemFunctionType = TargetCompendiumType and self.SubModuleConfig.SystemTypeList[TargetCompendiumType]
    if TargetSystemFunctionType and Params.SwitcherHandle then
      Params.SwitcherHandle:SetSwitcherParams(TargetSystemFunctionType, {
        CompendiumID = DeepLinkParams.CompendiumID
      })
      Params.SwitcherHandle:SetSystemFunctionActive({TargetSystemFunctionType})
    end
  end
end

function SM_Common_CompendiumUIMain:SwitchCompendium(Index, SourceCompendiumType)
  local CompendiumMainUISystem = self:GetSubModuleSystem("CompendiumUIMainSystem")
  local PopupModule = self:GetOtherSubModule("Popup")
  local SystemFunctionTypeList
  if CompendiumMainUISystem then
    SystemFunctionTypeList = {
      self.SubModuleConfig.SystemTypeList[Index]
    }
    if CompendiumMainUISystem:IsMainPageIndex(Index) then
      SystemFunctionTypeList = {
        _SP.SystemFunctionController.Config.SystemFunctionType.CompendiumUIMain
      }
      self.HandleProxy:SetSwitcherParams(SystemFunctionTypeList[1], {bBackToMain = true, SourceCompendiumType = SourceCompendiumType})
    end
    if SystemFunctionTypeList then
      self.HandleProxy:SetSystemFunctionActive(SystemFunctionTypeList)
    else
      PopupModule:ShowToastWidgetByID(1000012137)
    end
  end
end

function SM_Common_CompendiumUIMain:TryExitSystem()
  self:TrackDataReport_Compendium_Leave()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function SM_Common_CompendiumUIMain:GetCompendiumTrackActionID()
  return _SP.TrackSystem:GetActionID(self.TrackActionName) or -1
end

function SM_Common_CompendiumUIMain:GetCompendiumTrackTypeID(CompendiumType)
  local CompendiumTypeEnum = _SP.DataManager.DataEnumTypeConfig.CompendiumType
  if CompendiumType == CompendiumTypeEnum.Equipment then
    return 1
  elseif CompendiumType == CompendiumTypeEnum.Book then
    return 2
  elseif CompendiumType == CompendiumTypeEnum.Observation then
    return 3
  end
  return 0
end

function SM_Common_CompendiumUIMain:TrackDataReport_Compendium_Enter(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID(self.TrackActionName)
  event_data.enter_type = "1"
  event_data.red_dot = "1"
  _SP.Logger.LogFormat("[CompendiumUI][Track] handbook_enter action_id=%s", tostring(event_data.action_id))
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Compendium, config.SubCategoryType.Compendium_Enter, event_data)
end

function SM_Common_CompendiumUIMain:TrackDataReport_Compendium_Leave(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetCompendiumTrackActionID()
  _SP.Logger.LogFormat("[CompendiumUI][Track] handbook_leave action_id=%s", tostring(event_data.action_id))
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Compendium, config.SubCategoryType.Compendium_Leave, event_data)
end

function SM_Common_CompendiumUIMain:TrackDataReport_Compendium_Type_Click(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetCompendiumTrackActionID()
  event_data.handbook_type = self:GetCompendiumTrackTypeID(Params.CompendiumType)
  _SP.Logger.LogFormat("[CompendiumUI][Track] handbook_type_click action_id=%s handbook_type=%s", tostring(event_data.action_id), tostring(event_data.handbook_type))
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Compendium, config.SubCategoryType.Compendium_Type_Click, event_data)
end

function SM_Common_CompendiumUIMain:TrackDataReport_Compendium_Content_Click(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetCompendiumTrackActionID()
  event_data.handbook_type = self:GetCompendiumTrackTypeID(Params.CompendiumType)
  event_data.handbook_id = tonumber(Params.CompendiumID) or 0
  _SP.Logger.LogFormat("[CompendiumUI][Track] handbook_content_click action_id=%s handbook_type=%s handbook_id=%s", tostring(event_data.action_id), tostring(event_data.handbook_type), tostring(event_data.handbook_id))
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Compendium, config.SubCategoryType.Compendium_Content_Click, event_data)
end

return SM_Common_CompendiumUIMain

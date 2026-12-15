local s_CSM_G_WidgetFinder = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SMC_Common_Guide = require("Module/CommonSubModule/SubModule_Guide/SMC_Common_Guide")
local GuideStepBlockReason = SMC_Common_Guide.GuideStepBlockReason

function s_CSM_G_WidgetFinder:OnInitialize()
  self.SubModuleConfig = require("/Module/CommonSubModule/SubModule_Guide/SMC_Guide_Widget")
  self._WidgetFindFuntions = {
    [_SP.DataManager.DataEnumTypeConfig.EWidgetFindType.Default] = self._GetHighlightWidgetByViewModel,
    [_SP.DataManager.DataEnumTypeConfig.EWidgetFindType.WidgetName] = self._GetWidgetByName,
    [_SP.DataManager.DataEnumTypeConfig.EWidgetFindType.UniFallView] = self._GetUniFallViewWidgetByName
  }
end

function s_CSM_G_WidgetFinder:OnUnInitialize()
end

function s_CSM_G_WidgetFinder:FindWidgetByAreaType(UMG_Widgets, HighlightAreaType, FindType, bAllowFallbackWidget, bSilent)
  if HighlightAreaType then
    return self._WidgetFindFuntions[FindType](self, HighlightAreaType, UMG_Widgets, bAllowFallbackWidget, bSilent)
  end
  return nil
end

function s_CSM_G_WidgetFinder:ResolveCardDragParam(Param)
  local TargetIndex, CurrentIndex, FindType, Path = self:_ParseCardDragParam(Param)
  if nil == TargetIndex then
    return nil, nil, nil, nil
  end
  local Panel = self:_FindCardDragWidget(FindType, Path)
  if not Panel or nil == CurrentIndex then
    return TargetIndex, nil, nil, nil
  end
  local CardID = Panel:GetCardIDByIndex(CurrentIndex - 1)
  if nil == CardID or CardID < 0 then
    return TargetIndex, Panel, nil, nil
  end
  local CardData = Panel:GetCardDataByID(CardID)
  local EntryWidget = CardData and CardData.EntryWidget or nil
  return TargetIndex, Panel, CardID, EntryWidget
end

function s_CSM_G_WidgetFinder:_ResolveWidgetFindType(Token)
  local FindTypeEnum = _SP.DataManager.DataEnumTypeConfig.EWidgetFindType
  local NamedType = {
    Default = FindTypeEnum.Default,
    WidgetName = FindTypeEnum.WidgetName,
    UniFallView = FindTypeEnum.UniFallView
  }
  local FindType = NamedType[Token]
  if nil ~= FindType then
    return FindType
  end
  local FindTypeNumber = tonumber(Token)
  if FindTypeNumber == FindTypeEnum.Default or FindTypeNumber == FindTypeEnum.WidgetName or FindTypeNumber == FindTypeEnum.UniFallView then
    return FindTypeNumber
  end
  return nil
end

function s_CSM_G_WidgetFinder:_ParseCardDragParam(Param)
  if type(Param) ~= "string" or "" == Param then
    return nil, nil, nil, nil
  end
  local Parts = {}
  for Segment in string.gmatch(Param, "[^#]+") do
    Parts[#Parts + 1] = Segment
  end
  local TargetIndex = tonumber(Parts[1])
  local CurrentIndex = tonumber(Parts[2])
  if nil == TargetIndex or TargetIndex < 1 or math.floor(TargetIndex) ~= TargetIndex or nil == CurrentIndex or CurrentIndex < 1 or math.floor(CurrentIndex) ~= CurrentIndex then
    return nil, nil, nil, nil
  end
  local FindType = self:_ResolveWidgetFindType(Parts[3])
  if nil == FindType then
    return nil, nil, nil, nil
  end
  local Path = {}
  for Index = 4, #Parts do
    Path[#Path + 1] = Parts[Index]
  end
  local FindTypeEnum = _SP.DataManager.DataEnumTypeConfig.EWidgetFindType
  if FindType == FindTypeEnum.Default and 1 ~= #Path then
    return nil, nil, nil, nil
  end
  if FindType ~= FindTypeEnum.Default and #Path < 2 then
    return nil, nil, nil, nil
  end
  return TargetIndex, CurrentIndex, FindType, Path
end

function s_CSM_G_WidgetFinder:_FindCardDragWidget(FindType, Path)
  if nil == FindType or not Path then
    return nil
  end
  local FindTypeEnum = _SP.DataManager.DataEnumTypeConfig.EWidgetFindType
  if FindType == FindTypeEnum.Default then
    return self:FindWidgetByAreaType(nil, Path[1], FindType, false, true)
  end
  local UMGPath = {}
  for Index = 1, #Path - 1 do
    UMGPath[Index] = Path[Index]
  end
  return self:FindWidgetByAreaType(UMGPath, Path[#Path], FindType, false, true)
end

function s_CSM_G_WidgetFinder:ResolveDragWidgetParam(Param)
  if type(Param) ~= "string" or "" == Param then
    return nil, nil
  end
  local Bar = string.find(Param, "|", 1, true)
  if not Bar or Bar <= 1 or Bar >= #Param then
    return nil, nil
  end
  local SourceFindType, SourcePath = self:_ParseDragWidgetSide(string.sub(Param, 1, Bar - 1))
  local ReceiverFindType, ReceiverPath = self:_ParseDragWidgetSide(string.sub(Param, Bar + 1))
  return self:_FindCardDragWidget(SourceFindType, SourcePath), self:_FindCardDragWidget(ReceiverFindType, ReceiverPath)
end

function s_CSM_G_WidgetFinder:ResolveWidgetFindParam(Param)
  if type(Param) ~= "string" or "" == Param then
    return nil
  end
  local FindType, Path = self:_ParseDragWidgetSide(Param)
  return self:_FindCardDragWidget(FindType, Path)
end

function s_CSM_G_WidgetFinder:ParseClickWidgetParam(Param, DefaultFindType)
  if type(Param) ~= "string" or "" == Param then
    return nil, nil
  end
  local FindTypeEnum = _SP.DataManager.DataEnumTypeConfig.EWidgetFindType
  local FindType = DefaultFindType or FindTypeEnum.Default
  local Name = Param
  local Bar = string.find(Param, "|", 1, true)
  if Bar then
    FindType = self:_ResolveWidgetFindType(string.match(string.sub(Param, 1, Bar - 1), "^%s*(.-)%s*$"))
    if nil == FindType then
      return nil, nil
    end
    Name = string.sub(Param, Bar + 1)
  end
  local Hash = string.find(Name, "#", 1, true)
  if Hash then
    Name = string.sub(Name, 1, Hash - 1)
  end
  Name = string.match(Name, "^%s*(.-)%s*$")
  if "" == Name then
    return nil, nil
  end
  return FindType, Name
end

function s_CSM_G_WidgetFinder:GetClickWidgetParamName(Param, DefaultFindType)
  local _, Name = self:ParseClickWidgetParam(Param, DefaultFindType)
  return Name
end

function s_CSM_G_WidgetFinder:ResolveClickWidgetParam(Param, UMG_Widgets, DefaultFindType)
  local FindType, Name = self:ParseClickWidgetParam(Param, DefaultFindType)
  if nil == FindType then
    return nil
  end
  local FindTypeEnum = _SP.DataManager.DataEnumTypeConfig.EWidgetFindType
  local Widget = self:FindWidgetByAreaType(UMG_Widgets, Name, FindType, false, true)
  if Widget or FindType == FindTypeEnum.WidgetName then
    return Widget
  end
  return self:FindWidgetByAreaType(UMG_Widgets, Name, FindTypeEnum.WidgetName, false, true)
end

function s_CSM_G_WidgetFinder:_ParseDragWidgetSide(Side)
  if type(Side) ~= "string" then
    return nil, nil
  end
  Side = string.match(Side, "^%s*(.-)%s*$")
  local SplitAt = string.find(Side, "#", 1, true)
  if not SplitAt or SplitAt <= 1 then
    return nil, nil
  end
  local FindType = self:_ResolveWidgetFindType(string.match(string.sub(Side, 1, SplitAt - 1), "^%s*(.-)%s*$"))
  if nil == FindType then
    return nil, nil
  end
  local Path = {}
  for Segment in string.gmatch(string.sub(Side, SplitAt + 1), "[^#]+") do
    local Trimmed = string.match(Segment, "^%s*(.-)%s*$")
    if "" ~= Trimmed then
      Path[#Path + 1] = Trimmed
    end
  end
  local FindTypeEnum = _SP.DataManager.DataEnumTypeConfig.EWidgetFindType
  if FindType == FindTypeEnum.Default and 1 ~= #Path then
    return nil, nil
  end
  if FindType ~= FindTypeEnum.Default and #Path < 2 then
    return nil, nil
  end
  return FindType, Path
end

function s_CSM_G_WidgetFinder:IsUMGValid(guide_step_cfg)
  if not guide_step_cfg then
    return false, GuideStepBlockReason.InvalidSetup
  end
  local UMG_Widgets = guide_step_cfg.UMG_Widget
  local Widget, ControllerID = self:_GetUMGRoot(UMG_Widgets)
  if not Widget then
    return false, GuideStepBlockReason.WidgetNotFound
  end
  if not _SP.UIManager:IsWidgetOpened(ControllerID) then
    return false, GuideStepBlockReason.WidgetNotOpened
  end
  local TargetVisibility = Widget:GetVisibility()
  if TargetVisibility == UE.ESlateVisibility.Collapsed or TargetVisibility == UE.ESlateVisibility.Hidden then
    return false, GuideStepBlockReason.WidgetHidden
  end
  local TargetController = _SP.UIManager:FindControllerByID(ControllerID)
  if not TargetController then
    return false, GuideStepBlockReason.ControllerNotFound
  end
  local Anims = guide_step_cfg.BlockingAnimations
  if Anims and #Anims > 0 then
    for _, animationName in ipairs(Anims) do
      local WidgetAnim = Widget[animationName]
      if WidgetAnim and Widget:IsAnimationPlaying(WidgetAnim) then
        return false, GuideStepBlockReason.AnimationPlaying
      end
    end
  end
  return true, GuideStepBlockReason.None
end

function s_CSM_G_WidgetFinder:IsHighlightWidgetValid(guide_step_cfg)
  if not guide_step_cfg then
    return false, GuideStepBlockReason.InvalidSetup
  end
  local umg_widgets = guide_step_cfg.UMG_Widget
  local highlight_widgets = guide_step_cfg.HighLightWidget
  if not (umg_widgets and highlight_widgets) or 0 == #highlight_widgets then
    return true, GuideStepBlockReason.None
  end
  local find_types = guide_step_cfg.HighlightWidgetFindType
  for index, area_type in ipairs(highlight_widgets) do
    local find_type = find_types and find_types[index] or _SP.DataManager.DataEnumTypeConfig.EWidgetFindType.Default
    local widget = self:FindWidgetByAreaType(umg_widgets, area_type, find_type, false)
    if not widget then
      _SP.Logger.LogWithGFrameNumber("[Guide] IsHighlightWidgetValid is not find.")
      return false, GuideStepBlockReason.HighlightWidgetMissing
    end
    if guide_step_cfg.CheckVisibility ~= false and UE.UUWidgetExtensionHelper.IsWidgetRealVisible(widget, true, true, true) ~= true then
      _SP.Logger.LogWithGFrameNumber("[Guide] IsHighlightWidgetValid is invisible.")
      return false, GuideStepBlockReason.HighlightNotVisible
    end
    if 1 == guide_step_cfg.CheckIsWidgetCenterInHit and true ~= _SP.UIManager:IsWidgetCenterInHitPath(widget) then
      _SP.Logger.LogWithGFrameNumber("[Guide] IsHighlightWidgetValid is not hit.")
      return false, GuideStepBlockReason.HighlightNotInHitPath
    end
  end
  return true, GuideStepBlockReason.None
end

function s_CSM_G_WidgetFinder:IsHighlightWidgetRealVisible(guide_step_cfg)
  if not guide_step_cfg then
    return false, GuideStepBlockReason.InvalidSetup
  end
  local umg_widgets = guide_step_cfg.UMG_Widget
  local highlight_widgets = guide_step_cfg.HighLightWidget
  if not highlight_widgets or 0 == #highlight_widgets then
    return true, GuideStepBlockReason.None
  end
  local find_types = guide_step_cfg.HighlightWidgetFindType
  for index, area_type in ipairs(highlight_widgets) do
    local find_type = find_types and find_types[index] or _SP.DataManager.DataEnumTypeConfig.EWidgetFindType.Default
    local widget = self:FindWidgetByAreaType(umg_widgets, area_type, find_type, false, true)
    if not widget or UE.UKismetSystemLibrary.IsValid(widget) ~= true then
      return false, GuideStepBlockReason.HighlightWidgetMissing
    end
    if guide_step_cfg.CheckVisibility ~= false and true ~= UE.UUWidgetExtensionHelper.IsWidgetRealVisible(widget, true, true, true) then
      return false, GuideStepBlockReason.HighlightNotVisible
    end
  end
  return true, GuideStepBlockReason.None
end

function s_CSM_G_WidgetFinder:_GetUMGRoot(UMG_Widgets)
  local Root_Widget_Name = UMG_Widgets and UMG_Widgets[1] or nil
  if not Root_Widget_Name then
    return nil
  end
  local UserWidget, AssetCount, UserWidgetID = _SP.UIManager:GetUserWidgetByAssetName(Root_Widget_Name)
  if not UserWidget then
    return nil
  end
  return UserWidget, UserWidgetID
end

function s_CSM_G_WidgetFinder:_GetUMG(UMG_Widgets, bAllowFallbackWidget, bSilent)
  local UserWidget, UserWidgetID = self:_GetUMGRoot(UMG_Widgets)
  if not bSilent then
    _SP.Logger.LogFormat("[Guide] UserWidget: {%s}, UserWidgetID: {%s}", UserWidget, UserWidgetID)
  end
  if not UserWidget then
    return nil
  end
  local TargetWidget = UserWidget
  for i = 2, #UMG_Widgets do
    local _tmp_TargetWidget
    local UniFallViewIndex = tonumber(UMG_Widgets[i])
    if UniFallViewIndex then
      UniFallViewIndex = math.max(UniFallViewIndex - 1, 0)
      _tmp_TargetWidget = TargetWidget:GetEntryWidgetFromItem(math.tointeger(UniFallViewIndex))
      if not bSilent then
        _SP.Logger.LogFormat("[Guide]GetEntryWidgetFromItem: {%s}, TargetWidget: {%s}, EntryWidget: {%s}", UMG_Widgets[i], TargetWidget, _tmp_TargetWidget)
      end
    else
      local __tmpOutWidgetName
      _tmp_TargetWidget, __tmpOutWidgetName = UE.USPUIFunctionLibrary.FindWidgetByName(TargetWidget, UMG_Widgets[i])
      if not bSilent then
        _SP.Logger.LogFormat("[Guide]FindWidgetByName: {%s}, TargetWidget: {%s}, OutWidgetName: {%s}", UMG_Widgets[i], TargetWidget, __tmpOutWidgetName)
      end
    end
    if not _tmp_TargetWidget then
      if not bSilent then
        _SP.Logger.LogError("[Guide]: Failed to find widget: " .. tostring(UMG_Widgets[i]) .. " in UserWidget: " .. tostring(UserWidget))
      end
      if false == bAllowFallbackWidget then
        return nil
      end
      return TargetWidget
    end
    TargetWidget = _tmp_TargetWidget
  end
  return TargetWidget
end

function s_CSM_G_WidgetFinder:_GetWidgetByName(WidgetName, UMG_Widgets, bAllowFallbackWidget, bSilent)
  local TargetWidget = self:_GetUMG(UMG_Widgets, bAllowFallbackWidget, bSilent)
  if not TargetWidget then
    return nil
  end
  local Out_Target, Out_TargetName = UE.USPUIFunctionLibrary.FindWidgetByName(TargetWidget, WidgetName)
  if not bSilent then
    _SP.Logger.LogFormat("[Guide]FindWidgetByName: {%s}, Out_Target: {%s}, Out_TargetName: {%s}", WidgetName, Out_Target, Out_TargetName)
  end
  return Out_Target
end

function s_CSM_G_WidgetFinder:_GetUniFallViewWidgetByName(InParam, UMG_Widgets, bAllowFallbackWidget, bSilent)
  local TargetWidget = self:_GetUMG(UMG_Widgets, bAllowFallbackWidget, bSilent)
  if not TargetWidget then
    return nil
  end
  local Index = tonumber(InParam) or 0
  Index = Index - 1
  Index = math.max(Index, 0)
  local _i_index = math.tointeger(Index)
  local EntryWidget = TargetWidget:GetEntryWidgetFromItem(_i_index)
  if not bSilent then
    _SP.Logger.LogFormat("[Guide]GetEntryWidgetFromItem: {%s}, EntryWidget: {%s}", Index, EntryWidget)
  end
  return EntryWidget
end

function s_CSM_G_WidgetFinder:_ParseHighlightAreaType(HighlightAreaType)
  if type(HighlightAreaType) ~= "string" then
    return HighlightAreaType, nil
  end
  local ParsedHighlightAreaType, ParsedParam = string.match(HighlightAreaType, "^(.-)%((.-)%)$")
  if not ParsedHighlightAreaType then
    return HighlightAreaType, nil
  end
  local NumberParam = tonumber(ParsedParam)
  if nil ~= NumberParam then
    ParsedParam = NumberParam
  end
  return ParsedHighlightAreaType, ParsedParam
end

function s_CSM_G_WidgetFinder:_GetHighlightWidgetByViewModel(HighlightAreaType)
  local HighlightAreaInfoList = self.SubModuleConfig.HighlightAreaInfoList
  local ParsedHighlightAreaType, ParsedParam = self:_ParseHighlightAreaType(HighlightAreaType)
  local HighlightAreaInfo = HighlightAreaInfoList[HighlightAreaType]
  HighlightAreaInfo = HighlightAreaInfo or HighlightAreaInfoList[ParsedHighlightAreaType]
  if not HighlightAreaInfo then
    return nil
  end
  local Module = self:GetOtherSubModule(HighlightAreaInfo.ModuleName)
  if not Module then
    return nil
  end
  if HighlightAreaInfo.ModuleFunction then
    return self:_GetHighlightWidgetByModuleFunction(Module, HighlightAreaInfo.ModuleFunction)
  end
  local ViewModel = Module:GetViewModel()
  if not ViewModel then
    return nil
  end
  if HighlightAreaInfo.SubWidgetSearchFunction then
    return self:_GetHighlightWidgetBySearchFunction(ViewModel, HighlightAreaInfo.WidgetName, HighlightAreaInfo.SubWidgetSearchFunction, ParsedParam)
  elseif HighlightAreaInfo.SubWidgetNameList then
    return self:_GetHighlightWidgetBySubWidgetNameList(ViewModel, HighlightAreaInfo.WidgetName, HighlightAreaInfo)
  end
  return nil
end

function s_CSM_G_WidgetFinder:_GetHighlightWidgetByModuleFunction(Module, ModuleFunction)
  local Widget
  local FuncName = ModuleFunction.FuncName
  local Param = ModuleFunction.Param
  local Result = false
  if type(Param) == "table" then
    Result, Widget = pcall(Module[FuncName], Module, table.unpack(Param))
  else
    Result, Widget = pcall(Module[FuncName], Module, Param)
  end
  return Widget
end

function s_CSM_G_WidgetFinder:_GetHighlightWidgetBySearchFunction(ViewModel, szRootWidget, SubWidgetSearchFunction, DynamicParam)
  local Widget = ViewModel:GetWidgetLuaObject(szRootWidget)
  if not Widget then
    return nil
  end
  local FuncName = SubWidgetSearchFunction.FuncName
  local Param = SubWidgetSearchFunction.Param
  if SubWidgetSearchFunction.ParamType == "Dynamic" then
    if nil == DynamicParam then
      return nil
    end
    Param = DynamicParam
  end
  local Result = false
  if type(Param) == "table" then
    Result, Widget = pcall(Widget[FuncName], Widget, table.unpack(Param))
  else
    Result, Widget = pcall(Widget[FuncName], Widget, Param)
  end
  if not Widget then
    return Widget
  end
  return Widget
end

function s_CSM_G_WidgetFinder:_GetHighlightWidgetBySubWidgetNameList(ViewModel, szRootWidget, HighlightAreaInfo)
  local Widget = ViewModel:GetWidgetBlueprintObject(szRootWidget)
  if not Widget then
    return nil
  end
  local SubWidgetNameList = HighlightAreaInfo.SubWidgetNameList
  local Length = _SP.SPUtil.CountTableNum(SubWidgetNameList)
  if Length > 0 then
    for index, SubWidgetInfo in ipairs(SubWidgetNameList) do
      local SubWidgetName = SubWidgetInfo.SubWidgetName
      local UniFallViewIndex = SubWidgetInfo.UniFallViewIndex
      if not Widget[SubWidgetName] then
        return nil
      end
      Widget = Widget[SubWidgetName]
      if UniFallViewIndex and UniFallViewIndex >= 0 then
        Widget = Widget:GetEntryWidgetFromItem(UniFallViewIndex)
      end
      if not Widget then
        return nil
      end
    end
  end
  return Widget
end

function s_CSM_G_WidgetFinder:CallHighlightLogic(area_type, phase, guide_info)
  local info_list = self.SubModuleConfig and self.SubModuleConfig.HighlightAreaInfoList
  if not info_list then
    _SP.Logger.LogWarn("[Guide] CallHighlightLogic: HighlightAreaInfoList missing")
    return false
  end
  if type(area_type) ~= "string" or "" == area_type then
    _SP.Logger.LogWarn("[Guide] CallHighlightLogic: registry key missing, phase=%s", tostring(phase))
    return false
  end
  local entry = info_list[area_type]
  if not entry then
    _SP.Logger.LogWarn("[Guide] CallHighlightLogic: registry key not found, area=%s, phase=%s", area_type, tostring(phase))
    return false
  end
  local func_info
  if "hide" == phase then
    func_info = entry.HideFunction
  else
    func_info = entry.ShowFunction
  end
  local func_name = type(func_info) == "table" and func_info.FuncName or nil
  if type(func_name) ~= "string" or "" == func_name then
    _SP.Logger.LogWarn("[Guide] CallHighlightLogic: %s function missing, area=%s", tostring(phase), area_type)
    return false
  end
  local module = entry.ModuleName and self:GetOtherSubModule(entry.ModuleName) or nil
  if not module then
    _SP.Logger.LogWarn("[Guide] CallHighlightLogic: module missing, module=%s, func=%s", tostring(entry.ModuleName), func_name)
    return false
  end
  local system = entry.SystemName and module:GetSubModuleSystem(entry.SystemName) or nil
  if not system then
    _SP.Logger.LogWarn("[Guide] CallHighlightLogic: system missing, module=%s, system=%s, func=%s", tostring(entry.ModuleName), tostring(entry.SystemName), func_name)
    return false
  end
  local fn = system[func_name]
  if type(fn) ~= "function" then
    _SP.Logger.LogWarn("[Guide] CallHighlightLogic: function missing, system=%s, func=%s", tostring(entry.SystemName), func_name)
    return false
  end
  local ok, err = pcall(fn, system, guide_info)
  if not ok then
    _SP.Logger.LogWarn("[Guide] CallHighlightLogic: %s raised: %s", func_name, tostring(err))
    return false
  end
  return true
end

function s_CSM_G_WidgetFinder:_TryExpandActivityButtonList(target_guide_step_cfg)
  if not target_guide_step_cfg or not target_guide_step_cfg.UMG_Widget then
    return
  end
  if #target_guide_step_cfg.UMG_Widget < 2 then
    return
  end
  local root_widget_name = target_guide_step_cfg.UMG_Widget[2]
  if "UMG_ActivityButtonList_2K" ~= root_widget_name then
    return
  end
  local _user_widget, _asset_count, user_widget_id = _SP.UIManager:GetUserWidgetByAssetName(root_widget_name)
  if not user_widget_id then
    return
  end
  local activity_button_list_controller = _SP.UIManager:FindControllerByID(user_widget_id)
  if not (activity_button_list_controller and activity_button_list_controller.GetIsExpandVisible) or not activity_button_list_controller.OnSwitchFoldMenu then
    return
  end
  if activity_button_list_controller:GetIsExpandVisible() then
    activity_button_list_controller:OnSwitchFoldMenu()
  end
  activity_button_list_controller:SetIsAlwaysVisible(true)
end

return s_CSM_G_WidgetFinder

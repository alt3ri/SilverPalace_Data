local s_CSM_DG_DetectiveGuide = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_DG_DetectiveGuide:OnConstruct(waitingList)
  self.CurShownSystemFunctionType = nil
  self.SystemFunctionTypeList = {}
  self.GuideMoudleName = {MainHUD_BigWorld = true, MainHUD_MainMenu = true}
  self.Delegate_OnSelectSystemFunctionType = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_InitDataFinish = _SP.DeclarationUtil.LuaDelegate()
  self.bFromMainMenu = false
  self.CurActiveParams = nil
end

function s_CSM_DG_DetectiveGuide:OnInitialize(waitingList)
  self:PreLoadDataModule(waitingList)
  self:InitSystemFunctionTypeList()
  self:InitializeIconLoader()
  self:InitAsset(waitingList)
  self.DetectiveGuideDailyActivity = self:GetOtherSubModule("DetectiveGuideDailyActivity")
  self.StaminaExchangeModule = self:GetOtherSubModule("StaminaExchange")
end

function s_CSM_DG_DetectiveGuide:OnUnInitialize()
  self:UnInitializeIconLoader()
end

function s_CSM_DG_DetectiveGuide:OnActive()
  self.Delegate_InitDataFinish:ExecuteIfBind()
end

function s_CSM_DG_DetectiveGuide:OnClear(waitingList)
end

function s_CSM_DG_DetectiveGuide:OnSystemFunctionActive(Params, SystemFunctionType)
  if not self:CheckDataModuleValid() then
    self.ParentSubModule:TryExitSystem()
  end
  if Params.ObserverParams and Params.ObserverParams.Guide_Highlight then
    self.GuideParams = Params.ObserverParams.Guide_Highlight
    return
  end
  if Params.SwitcherParams then
    local CopyParams = {}
    if Params.SwitcherParams.Params then
      CopyParams = _SP.DeepCopyTable(Params.SwitcherParams.Params, {})
    end
    self:SetCurShownSystemFunctionType(Params.SwitcherParams.LastShownSystemFunctionType, CopyParams)
    local SwitcherHandle = Params.SwitcherHandle
    if SwitcherHandle then
      SwitcherHandle:SetSwitcherParams(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DetectiveGuide, nil)
    end
  else
    local ActiveParams = Params.ActiveParams
    if ActiveParams.SystemJump and _SP.SPUtil.CountTableNum(ActiveParams.SystemJump) > 0 then
      local SystemJump = ActiveParams.SystemJump
      local SystemJumpParams = {}
      local SystemFunctionType
      if SystemJump.IntArgs and #SystemJump.IntArgs > 0 then
        SystemFunctionType = SystemJump.IntArgs[1]
        local TempIntArgs = {}
        for i = 2, #SystemJump.IntArgs do
          TempIntArgs[#TempIntArgs + 1] = SystemJump.IntArgs[i]
        end
        if #TempIntArgs > 0 then
          SystemJumpParams.IntArgs = TempIntArgs
        end
      end
      if SystemJump.StrArgs and #SystemJump.StrArgs > 0 and SystemJump.StrArgs[1] == "MainMenu" then
        self.bFromMainMenu = true
      end
      SystemJumpParams.StrArgs = SystemJump.StrArgs
      SystemJumpParams.Desc = SystemJump.Desc
      if SystemFunctionType then
        if 0 == _SP.SPUtil.CountTableNum(SystemJumpParams) then
          self:SetCurShownSystemFunctionType(SystemFunctionType)
        else
          self:SetCurShownSystemFunctionType(SystemFunctionType, {SystemJump = SystemJumpParams})
        end
      else
        self:InitSelectSystemFunctionType()
      end
    else
      self:InitSelectSystemFunctionType()
    end
  end
  self.DetectiveGuideDailyActivity = self:GetOtherSubModule("DetectiveGuideDailyActivity")
  if self.DetectiveGuideDailyActivity then
    self.bJumpBack = _SP.SystemFunctionController:IsGroupJumpingBack("DetectiveGuide")
    local currentSystemFunctionType = self:GetCurShownSystemFunctionType()
    self.isDailyActivityTab = currentSystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DailyActivity
    self.JumpFrom = _SP.SystemFunctionController:GetAnotherSwitchingGroup("DetectiveGuide")
    if not self.bJumpBack and self.isDailyActivityTab and self.GuideMoudleName[self.JumpFrom] then
      self.DetectiveGuideDailyActivity:TrackDailyMission("Guideline")
    end
  end
  self.ViewModel:OpenWidget("UMG_DetectiveGuideUI_MainPanel_V2")
end

function s_CSM_DG_DetectiveGuide:OnSystemFunctionDeActive(Params, SystemFunctionType)
  local Params = self:GetCurShownSystemFunctionTypeDeActiveParams()
  self.ParentSubModule.ProxyHandle:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.DetectiveGuide, {
    LastShownSystemFunctionType = self.CurShownSystemFunctionType,
    Params = Params
  })
  self.ViewModel:CloseWidget("UMG_DetectiveGuideUI_MainPanel_V2")
end

function s_CSM_DG_DetectiveGuide:GetCurShownSystemFunctionTypeDeActiveParams()
  if not self.CurShownSystemFunctionType then
    return {}
  end
  local Config = self:GetSystemFunctionTypeConfig(self.CurShownSystemFunctionType)
  local GetDeActiveParamsFunctionName = Config.GetDeActiveParamsFunctionName
  local SubModuleName = Config.SubModuleName
  local CurShownSubModule = self:GetOtherSubModule(SubModuleName)
  if CurShownSubModule and GetDeActiveParamsFunctionName and type(CurShownSubModule[GetDeActiveParamsFunctionName]) == "function" then
    return CurShownSubModule[GetDeActiveParamsFunctionName](CurShownSubModule)
  end
  return {}
end

function s_CSM_DG_DetectiveGuide:OnGuideAction(ActionName)
  if self.GuideParams == nil or self.GuideParams.Params[1] ~= ActionName then
    return
  end
  self.GuideParams.Callback()
end

function s_CSM_DG_DetectiveGuide:InitSystemFunctionTypeList()
  local SystemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_DetectiveGuideUI_SystemTable)
  if not SystemTable then
    _SP.Logger.LogCfgError("C_DetectiveGuideUI_SystemTable", nil, nil, "s_CSM_DG_DetectiveGuide:InitSystemFunctionTypeList C_DetectiveGuideUI_SystemTable is nil")
    return
  end
  for SystemFunctionType, Config in pairs(SystemTable) do
    if _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType) then
      if Config.SubModuleName then
        self.SystemFunctionTypeList[#self.SystemFunctionTypeList + 1] = SystemFunctionType
        self.ParentSubModule.TabManager:RegisterTabContent(tostring(SystemFunctionType), Config.SubModuleName)
      else
        _SP.Logger.LogWarn("s_CSM_DG_DetectiveGuide:InitSystemFunctionTypeList SubModuleName is nil", SystemFunctionType)
      end
    end
  end
  table.sort(self.SystemFunctionTypeList, function(a, b)
    return SystemTable[a].DisplayPriority < SystemTable[b].DisplayPriority
  end)
end

function s_CSM_DG_DetectiveGuide:InitSelectSystemFunctionType()
  local FirstOpenSystemFunctionType = self.SystemFunctionTypeList[1]
  local bShowJumpAtStart = false
  for _, SystemFunctionType in pairs(self.SystemFunctionTypeList) do
    local Config = self:GetSystemFunctionTypeConfig(SystemFunctionType)
    if Config then
      local ShouldJumpAtStartFunctionName = Config.ShouldJumpAtStartFunctionName
      if ShouldJumpAtStartFunctionName and "" ~= ShouldJumpAtStartFunctionName and type(self.ParentSubModule[ShouldJumpAtStartFunctionName]) == "function" and self.ParentSubModule[ShouldJumpAtStartFunctionName](self.ParentSubModule) then
        FirstOpenSystemFunctionType = SystemFunctionType
        bShowJumpAtStart = true
        break
      end
    end
  end
  local bIsDailyActivityAutoJump
  if not bShowJumpAtStart and FirstOpenSystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DailyActivity and self.SystemFunctionTypeList[2] then
    FirstOpenSystemFunctionType = self.SystemFunctionTypeList[2]
    bIsDailyActivityAutoJump = true
  end
  if FirstOpenSystemFunctionType then
    self:SetCurShownSystemFunctionType(FirstOpenSystemFunctionType, {bIsDailyActivityAutoJump})
  end
end

function s_CSM_DG_DetectiveGuide:InitAsset(waitingList)
  local IconPathList = {}
  for _, SystemFunctionType in pairs(self.SystemFunctionTypeList) do
    local Config = self:GetSystemFunctionTypeConfig(SystemFunctionType)
    if Config and Config.TabIconPath and Config.TabIconPath ~= "" then
      IconPathList[#IconPathList + 1] = Config.TabIconPath
    end
  end
  if #IconPathList > 0 then
    self.WaitingListHandle_AssetLoaded = waitingList:RegisterWaitingList("DetectiveGuideUI-AssetLoaded")
    self:LoadIconList(IconPathList, self, self.OnAssetLoadedFinished)
  end
end

function s_CSM_DG_DetectiveGuide:OnAssetLoadedFinished(DelegateID)
  if self.WaitingListHandle_AssetLoaded then
    self.WaitingListHandle_AssetLoaded:OnWaitingOver()
  end
end

function s_CSM_DG_DetectiveGuide:SetCurShownSystemFunctionType(InSystemFunctionType, Params)
  if self.CurShownSystemFunctionType == InSystemFunctionType then
    return
  end
  local bIsValid = false
  for _, SystemFunctionType in pairs(self.SystemFunctionTypeList) do
    if SystemFunctionType == InSystemFunctionType then
      bIsValid = true
      break
    end
  end
  if not bIsValid then
    _SP.Logger.LogWarn("[s_CSM_DG_DetectiveGuide] SetCurShownSystemFunctionType: InSystemFunctionType is Lock !", InSystemFunctionType)
    return
  end
  self.CurShownSystemFunctionType = InSystemFunctionType
  self.CurActiveParams = Params
  self.ParentSubModule.TabManager:SwitchTab(tostring(InSystemFunctionType))
  self.Delegate_OnSelectSystemFunctionType:ExecuteIfBind(InSystemFunctionType)
end

function s_CSM_DG_DetectiveGuide:Bind_Delegate_OnSelectSystemFunctionType(LuaObject, Callback, ...)
  self.Delegate_OnSelectSystemFunctionType:Bind(LuaObject, Callback, ...)
end

function s_CSM_DG_DetectiveGuide:UnBind_Delegate_OnSelectSystemFunctionType()
  self.Delegate_OnSelectSystemFunctionType:UnBind()
end

function s_CSM_DG_DetectiveGuide:Bind_Delegate_InitDataFinish(LuaObject, Callback, ...)
  self.Delegate_InitDataFinish:Bind(LuaObject, Callback, ...)
end

function s_CSM_DG_DetectiveGuide:UnBind_Delegate_InitDataFinish()
  self.Delegate_InitDataFinish:UnBind()
end

function s_CSM_DG_DetectiveGuide:GetSystemFunctionTypeList()
  return self.SystemFunctionTypeList
end

function s_CSM_DG_DetectiveGuide:GetCurShownSystemFunctionType()
  return self.CurShownSystemFunctionType
end

function s_CSM_DG_DetectiveGuide:GetCurCurrencyListInfoList()
  local Config = self:GetSystemFunctionTypeConfig(self.CurShownSystemFunctionType)
  if not Config or not Config.ItemIDListOfCurrencyList then
    return {}
  end
  local CurrencyListInfoList = {}
  for _, ItemID in pairs(Config.ItemIDListOfCurrencyList) do
    local bShowAddButton = false
    if self.StaminaExchangeModule and self.StaminaExchangeModule:GetStaminaTypeByItemID(ItemID, true) then
      bShowAddButton = true
    end
    local CurrencyListInfo = {ItemID = ItemID, bShowAddButton = bShowAddButton}
    CurrencyListInfoList[#CurrencyListInfoList + 1] = CurrencyListInfo
  end
  return CurrencyListInfoList
end

function s_CSM_DG_DetectiveGuide:GetCurFeatureKey()
  local Config = self:GetSystemFunctionTypeConfig(self.CurShownSystemFunctionType)
  if Config then
    return Config.FeatureKey
  end
end

function s_CSM_DG_DetectiveGuide:GetSystemFunctionTypeConfig(InSystemFunctionType)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_DetectiveGuideUI_SystemTable, InSystemFunctionType)
  if Config then
    return Config
  else
    _SP.Logger.LogCfgError("C_DetectiveGuideUI_SystemTable", InSystemFunctionType, nil, "s_CSM_DG_DetectiveGuide:GetSystemConfig - SystemFunctionType not found in C_DetectiveGuideUI_SystemTable, SystemFunctionType=%s", tostring(InSystemFunctionType))
    return nil
  end
end

function s_CSM_DG_DetectiveGuide:GetBgCommonInAnimationName()
  local AnimationName = ""
  if self.bFromMainMenu then
    AnimationName = "Menu_To_DetectiveGuide"
  else
    AnimationName = "DetectiveGuide_In"
  end
  return AnimationName
end

function s_CSM_DG_DetectiveGuide:InitializeIconLoader()
  self.IconLoader = _SP.UIManager:CreateIconLoader("s_CSM_DG_DetectiveGuide")
end

function s_CSM_DG_DetectiveGuide:UnInitializeIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function s_CSM_DG_DetectiveGuide:LoadIcon(IconPath, LuaObject, Callback, ...)
  self.IconLoader:LoadIcon(IconPath, LuaObject, Callback, ...)
end

function s_CSM_DG_DetectiveGuide:LoadIconList(IconPathList, LuaObject, Callback, ...)
  self.IconLoader:LoadIconList(IconPathList, LuaObject, Callback, ...)
end

function s_CSM_DG_DetectiveGuide:OnTabPreInitialize(SystemFunctionType)
end

function s_CSM_DG_DetectiveGuide:OnTabPreActive(SystemFunctionType)
  SystemFunctionType = tonumber(SystemFunctionType)
  if not SystemFunctionType then
    _SP.Logger.LogWarn("s_CSM_DG_DetectiveGuide:OnTabPreActive SystemFunctionType is not number", SystemFunctionType)
    return
  end
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_DetectiveGuideUI_SystemTable, SystemFunctionType)
  if Config and Config.SubModuleName then
    local SubModule = self:GetOtherSubModule(Config.SubModuleName)
    if not SubModule then
      _SP.Logger.LogError("[DG] OnTabPreActive: sub module not found, name=%s type=%s", tostring(Config.SubModuleName), tostring(SystemFunctionType))
      return
    end
    local SubModuleViewModel = SubModule:GetViewModel()
    local Controller = SubModuleViewModel and SubModuleViewModel:GetWidgetLuaObject(Config.WidgetName)
    if not Controller then
      _SP.Logger.LogError("[DG] OnTabPreActive: content controller is nil, widget=%s type=%s", tostring(Config.WidgetName), tostring(SystemFunctionType))
      return
    end
    local Controller_MainPanel = self.ViewModel:GetWidgetLuaObject("UMG_DetectiveGuideUI_MainPanel_V2")
    if not Controller_MainPanel then
      _SP.Logger.LogError("[DG] OnTabPreActive: MainPanel controller is nil, type=%s", tostring(SystemFunctionType))
      return
    end
    if Controller.InitializeTab then
      self.ViewModel:OpenWidget("UMG_DetectiveGuideUI_CharacterGuideBook")
      local CharacterGuideBookController = self.ViewModel:GetWidgetLuaObject("UMG_DetectiveGuideUI_CharacterGuideBook")
      if not CharacterGuideBookController then
        _SP.Logger.LogError("[DG] OnTabPreActive: CharacterGuideBook controller is nil, type=%s", tostring(SystemFunctionType))
        return
      end
      Controller:InitializeTab(CharacterGuideBookController.WidgetBP.CustomView_Tab)
      CharacterGuideBookController:AddContentToSlotPlay(Controller.WidgetBP, Controller.ControllerID)
      Controller_MainPanel:AddContentToMainPanel(CharacterGuideBookController.WidgetBP, CharacterGuideBookController.ControllerID)
    else
      self.ViewModel:CloseWidget("UMG_DetectiveGuideUI_CharacterGuideBook")
      Controller_MainPanel:AddContentToMainPanel(Controller.WidgetBP, Controller.ControllerID)
    end
  end
end

function s_CSM_DG_DetectiveGuide:PreLoadDataModule(waitingList)
  self.AbyssSystemModule = self:GetOtherSubModule("AbyssSystem")
  if self.AbyssSystemModule then
    self.AbyssSystemModule:InitNetData(waitingList)
  end
end

function s_CSM_DG_DetectiveGuide:CheckDataModuleValid()
  if self.AbyssSystemModule and not self.AbyssSystemModule:IsNetDataReady() then
    _SP.Logger.LogError("s_CSM_DG_DetectiveGuide:CheckDataModuleValid AbyssSystemModule Data is not valid")
    return false
  end
  return true
end

return s_CSM_DG_DetectiveGuide

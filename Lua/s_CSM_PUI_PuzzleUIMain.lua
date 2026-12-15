local s_CSM_PUI_PuzzleUIMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PUI_PuzzleUIMain:OnConstruct(waitingList)
end

function s_CSM_PUI_PuzzleUIMain:OnInitialize(waitingList)
  self.Dynamic_WidgetInfoMap = {}
end

function s_CSM_PUI_PuzzleUIMain:OnUnInitialize()
  for _, Info in pairs(self.Dynamic_WidgetInfoMap or {}) do
    if Info.ControllerID then
      _SP.UIManager.UILoader:DestroyCreatedUserWidget(Info.ControllerID)
    end
    if Info.HandleID then
      _SP.UIManager.UILoader:ReleaseLoadedAsset(Info.HandleID)
    end
  end
  self.Dynamic_WidgetInfoMap = {}
end

function s_CSM_PUI_PuzzleUIMain:OnInitializeNetworkData(waitingList)
end

function s_CSM_PUI_PuzzleUIMain:OnActive()
end

function s_CSM_PUI_PuzzleUIMain:OnClear(waitingList)
end

function s_CSM_PUI_PuzzleUIMain:RequestDynamicWidgetController(WidgetName, LuaObject, Callback, ...)
  local CurWidgetInfo, InfoIndex = self:GetDynamicWidgetInfoByWidgetName(WidgetName)
  if not CurWidgetInfo then
    return
  end
  local Info = {
    LuaObject = LuaObject,
    Callback = Callback,
    Args = {
      ...
    }
  }
  local WidgetController = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if WidgetController then
    Info.ControllerID = WidgetController.ControllerID
    self.Dynamic_WidgetInfoMap[WidgetName] = Info
    self:OnCreateWidgetFinish(1, WidgetName)
  else
    local HandleIDList = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, {
      self.SubModuleConfig.WidgetPanelList_Dynamic[InfoIndex]
    }, WidgetName, self, self.OnWidgetAssetLoaded, WidgetName)
    Info.HandleID = HandleIDList[1]
    self.Dynamic_WidgetInfoMap[WidgetName] = Info
  end
end

function s_CSM_PUI_PuzzleUIMain:OnWidgetAssetLoaded(HandleID, LoadedWidget, WidgetName)
  local ControllerIDList = _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self.ParentSubModule, self.ViewModel.ViewModelID, self, self.OnCreateWidgetFinish, WidgetName)
  self.Dynamic_WidgetInfoMap[WidgetName].ControllerID = ControllerIDList[1]
end

function s_CSM_PUI_PuzzleUIMain:OnCreateWidgetFinish(HandleID, WidgetName)
  if self.Dynamic_WidgetInfoMap[WidgetName] then
    local Callback = self.Dynamic_WidgetInfoMap[WidgetName].Callback
    local LuaObject = self.Dynamic_WidgetInfoMap[WidgetName].LuaObject
    local ControllerID = self.Dynamic_WidgetInfoMap[WidgetName].ControllerID
    local Args = self.Dynamic_WidgetInfoMap[WidgetName].Args or {}
    if LuaObject and Callback then
      Callback(LuaObject, ControllerID, table.unpack(Args))
    end
  end
end

function s_CSM_PUI_PuzzleUIMain:GetDynamicWidgetInfoByWidgetName(WidgetName)
  local CurWidgetInfo, InfoIndex
  for index, WidgetInfo in ipairs(self.SubModuleConfig.WidgetPanelList_Dynamic) do
    if WidgetInfo.WidgetName == WidgetName then
      InfoIndex = index
      CurWidgetInfo = WidgetInfo
      break
    end
  end
  return CurWidgetInfo, InfoIndex
end

return s_CSM_PUI_PuzzleUIMain

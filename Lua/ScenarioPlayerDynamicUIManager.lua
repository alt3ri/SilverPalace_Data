local ScenarioPlayerDynamicUIManager = _SP.LuaClass()

function ScenarioPlayerDynamicUIManager:OnConstruct(ScenarioModule)
  self.ScenarioModule = ScenarioModule
  self.Json = require("Util/Json/dkjson")
end

function ScenarioPlayerDynamicUIManager:OnInitialize()
end

function ScenarioPlayerDynamicUIManager:OnClear()
end

function ScenarioPlayerDynamicUIManager:LoadUserWidgets(WidgetPanelList, LuaObj, LuaCallBack)
  local UIWidgetAssetHandleList = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ScenarioModule, WidgetPanelList, self.ScenarioModule.SubModulePath, LuaObj, LuaCallBack)
  return UIWidgetAssetHandleList
end

function ScenarioPlayerDynamicUIManager:CreateUserWidget(UIWidgetAssetHandleList, LuaObj, LuaCallBack)
  local UIControllerIDs = _SP.UIManager.UILoader:CreateUserWidget_Dynamic(UIWidgetAssetHandleList, true, self.ScenarioModule, self.ScenarioModule.ViewModelID, LuaObj, LuaCallBack)
  return UIControllerIDs
end

function ScenarioPlayerDynamicUIManager:OpenDynamicWidget(ControllerID, UIParams, ScenarioInstanceID)
  local ViewModel = self.ScenarioModule:GetViewModel()
  local Controller = ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if Controller and Controller.OpenScenarioWidget then
    local Player = self.ScenarioModule.SubSystems.ScenarioSys.Players[ScenarioInstanceID]
    local OpenData
    if UIParams then
      if type(UIParams) == "table" then
        OpenData = UIParams
      else
        OpenData = self.Json.decode(UIParams)
      end
    end
    local bIs3DUI = OpenData and OpenData.bIs3DUI
    if Controller.PrepareScenarioWidgetOpen then
      Controller:PrepareScenarioWidgetOpen(bIs3DUI)
    end
    if Controller.SetScenarioUILayout then
      Controller:SetScenarioUILayout(Player and Player:GetScenarioUILayout() or nil)
    end
    if bIs3DUI and ScenarioInstanceID then
      local ScenarioPlayerManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UScenarioPlayerManager.StaticClass())
      if ScenarioPlayerManager then
        OpenData.ClapperTransform = ScenarioPlayerManager:GetClapperTransform(ScenarioInstanceID)
      end
    end
    if bIs3DUI then
      Controller:OpenScenarioWidget(OpenData)
    else
      ViewModel:OpenWidgetByID(ControllerID)
      Controller:OpenScenarioWidget(OpenData)
    end
  end
end

function ScenarioPlayerDynamicUIManager:CloseDynamicWidget(ControllerID)
  local ViewModel = self.ScenarioModule:GetViewModel()
  local Controller = ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if Controller and Controller.CloseScenarioWidget then
    if Controller.ScenarioUILayout then
      Controller.ScenarioUILayout:Freeze(Controller)
    end
    ViewModel:CloseWidgetByID(ControllerID)
    Controller:CloseScenarioWidget()
  end
end

function ScenarioPlayerDynamicUIManager:DestroyCreatedUserWidget(UIControllerIDs)
  local ViewModel = self.ScenarioModule:GetViewModel()
  for _, ControllerID in pairs(UIControllerIDs) do
    local Controller = ViewModel:GetWidgetLuaObjectByID(ControllerID)
    if Controller and Controller.SetScenarioUILayout then
      Controller:SetScenarioUILayout(nil)
    end
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
  end
end

function ScenarioPlayerDynamicUIManager:ReleaseUserWidgetAssets(UIWidgetAssetHandleList)
  if not UIWidgetAssetHandleList then
    return
  end
  for _, HandleID in ipairs(UIWidgetAssetHandleList) do
    _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
  end
end

return ScenarioPlayerDynamicUIManager

local s_CSM_GUI_UILoader = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GUI_UILoader:OnConstruct(waitingList)
end

function s_CSM_GUI_UILoader:OnInitialize(waitingList)
  self.PoolID2LoadHandle = {}
  self.LoadUICount = 0
  self.TimeoutSeconds = 10
  self.ProcessLoadUI = false
end

function s_CSM_GUI_UILoader:OnUnInitialize()
  for PoolID, _ in pairs(self.PoolID2LoadHandle) do
    self.PoolID2LoadHandle[PoolID]:ReleaseAll()
  end
  self.PoolID2LoadHandle = nil
end

function s_CSM_GUI_UILoader:_OnWidgetCreated(ControllerIDList, PoolID)
  _SP.Logger.LogWithGFrameNumber("[Gacha] s_CSM_GUI_UILoader:_OnWidgetCreated PoolID : %s", tostring(PoolID))
  local ControllerID = ControllerIDList[1]
  if nil == ControllerID then
    _SP.Logger.LogError("[Gacha] s_CSM_GUI_UILoader:_OnWidgetCreated PoolID : %s ControllerID is nil", tostring(PoolID))
    return
  end
  local WidgetController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if nil == WidgetController then
    _SP.Logger.LogError("[Gacha] s_CSM_GUI_UILoader:_OnWidgetCreated PoolID : %s WidgetController is nil", tostring(PoolID))
    return
  end
  _SP.Logger.LogWithGFrameNumber("[Gacha] s_CSM_GUI_UILoader:_OnWidgetCreated WidgetController.WidgetName : %s", tostring(WidgetController.WidgetName))
  self.LoadUICount = self.LoadUICount - 1
  if self.LoadUICount <= 0 then
    self.ProcessLoadUI = true
    self.ParentSubModule:OnUILoaderProcessed(true)
    self:_ClearTimeOutTimer()
  end
end

function s_CSM_GUI_UILoader:_TryLoadUI(PoolID)
  _SP.Logger.Log("[Gacha] s_CSM_GUI_UILoader:_TryLoadUI PoolID : %s", tostring(PoolID))
  if self.PoolID2LoadHandle[PoolID] ~= nil then
    _SP.Logger.Log("[Gacha] s_CSM_GUI_UILoader:_TryLoadUI is loaded, PoolID : %s", tostring(PoolID))
    return false
  end
  local GachaTypeShare = self.ParentSubModule.SubSystems.GachaUI:GetGachaTypeShare(PoolID)
  if not GachaTypeShare or not self.SubModuleConfig.GachaTypeShare2WidgetInfoPart[GachaTypeShare] then
    _SP.Logger.LogError("[Gacha] s_CSM_GUI_UILoader:_TryLoadUI PoolID : %s is wrong GachaTypeShare : %s", tostring(PoolID), tostring(GachaTypeShare))
    return false
  end
  local BGUMGName = self.ParentSubModule.SubSystems.GachaUI:GetBGUMGName(PoolID)
  if not BGUMGName then
    _SP.Logger.LogError("[Gacha] s_CSM_GUI_UILoader:_TryLoadUI PoolID : %s is wrong BGUMGName : %s", tostring(PoolID), tostring(BGUMGName))
    return false
  end
  _SP.Logger.Log("[Gacha] s_CSM_GUI_UILoader:_TryLoadUI BGUMGName : %s", tostring(BGUMGName))
  local UIBGUMGName = self.ParentSubModule.SubSystems.GachaUI:GetUIBGUMGName(PoolID)
  if not UIBGUMGName then
    _SP.Logger.LogError("[Gacha] s_CSM_GUI_UILoader:_TryLoadUI PoolID : %s is wrong UIBGUMGName : %s", tostring(PoolID), tostring(UIBGUMGName))
    return false
  end
  _SP.Logger.Log("[Gacha] s_CSM_GUI_UILoader:_TryLoadUI UIBGUMGName : %s", tostring(UIBGUMGName))
  local BGUMGPath = string.format(self.SubModuleConfig.GachaPoolBgBPPathPart, tostring(BGUMGName), tostring(BGUMGName))
  _SP.Logger.Log("[Gacha] s_CSM_GUI_UILoader:_TryLoadUI BGUMGPath : %s", tostring(BGUMGPath))
  local WidgetInfoPart = self.SubModuleConfig.GachaTypeShare2WidgetInfoPart[GachaTypeShare]
  local LoadInfoTbl = {
    WidgetName = UIBGUMGName,
    WindowLayer = WidgetInfoPart.WindowLayer,
    WidgetPath = BGUMGPath,
    ZOrder = WidgetInfoPart.ZOrder,
    LuaFile = WidgetInfoPart.LuaFile
  }
  local Handle = _SP.UIManager:RequestUILoadHandle({LoadInfoTbl}, self.ParentSubModule, "s_CSM_GUI_UILoader")
  self.PoolID2LoadHandle[PoolID] = Handle
  Handle:BindWidgetCreatedEvent(self, self._OnWidgetCreated, PoolID)
  Handle:LoadWidget()
  Handle:CreateWidget(PoolID)
  return true
end

function s_CSM_GUI_UILoader:TryLoadUI()
  _SP.Logger.Log("[Gacha] s_CSM_GUI_UILoader:TryLoadUI")
  local ValidPoolList = self.ParentSubModule.SubSystems.GachaUI:GetValidPoolList()
  for _, ValidPool in ipairs(ValidPoolList) do
    if self:_TryLoadUI(ValidPool.PoolID) then
      self.LoadUICount = self.LoadUICount + 1
    end
  end
  _SP.Logger.Log("[Gacha] s_CSM_GUI_UILoader:TryLoadUI LoadUICount : %s", tostring(self.LoadUICount))
  self:_ClearTimeOutTimer()
  if self.LoadUICount <= 0 then
    self.ProcessLoadUI = true
    self.ParentSubModule:OnUILoaderProcessed(false)
  else
    self.CountDownHandle = self.ViewModel:StartTimer_Callback(self.TimeoutSeconds, self, self._LoadUITimeOutHandle, {})
  end
end

function s_CSM_GUI_UILoader:_LoadUITimeOutHandle()
  _SP.Logger.Log("[Gacha] s_CSM_GUI_UILoader:_LoadUITimeOutHandle self.LoadUICount : %s", tostring(self.LoadUICount))
  if not self.ProcessLoadUI then
    self:_ClearTimeOutTimer()
    self.LoadUICount = 0
    self.ProcessLoadUI = true
    self.ParentSubModule:OnUILoaderProcessed(false)
  end
end

function s_CSM_GUI_UILoader:_ClearTimeOutTimer()
  if self.CountDownHandle then
    self.ViewModel:ClearTimer(self.CountDownHandle)
    self.CountDownHandle = nil
  end
end

return s_CSM_GUI_UILoader

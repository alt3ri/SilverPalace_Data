local s_BW_POIT_POITask_Street = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_POIT_POITask_Street:OnConstruct()
  self.POITaskStreetPhotoDeactiveDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SystemType = _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType
  self.TaskStreetPhotoHandle = nil
  self.Handler_Create = nil
  self.Handler_Destroy = nil
end

function s_BW_POIT_POITask_Street:OnInitialize()
  local TaskSystem = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  if TaskSystem and TaskSystem:GetSubModuleSystem("TaskInfoSystem") then
    self.TaskInfoSystem = TaskSystem:GetSubModuleSystem("TaskInfoSystem")
  end
  self.POITaskSystem = self.ParentSubModule:GetSubModuleSystem("POITask")
  self:RegisterPersistentTaskEvent()
  self.TaskStreetPhotoHandle = nil
  local GameplaySystemDispatcher = _SP.ModuleManager:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    self.GameplaySystemHandle = GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.POITaskStreet)
    self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
    self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
    self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
    self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
  end
  self.UIControllerSubModule = self:GetOtherSubModule("CommonUISubModule")
  if self.UIControllerSubModule then
    self.Bind_OnMainUIActive = self.UIControllerSubModule.Delegate_OnMainUIActive:Register(self, self.BackToMainUI)
  end
  self.systemActive = false
end

function s_BW_POIT_POITask_Street:OnGroupSwitchFinish(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
  if "GameplaySystemDispatcher" ~= SystemFunctionGroup_From then
    return
  end
end

function s_BW_POIT_POITask_Street:OnUnInitialize()
  self:UnRegisterPersistentTaskEvent()
  self.TaskStreetPhotoHandle = nil
  if self.UIControllerSubModule then
    self.UIControllerSubModule.Delegate_OnMainUIActive:UnRegister(self.Bind_OnMainUIActive)
  end
end

function s_BW_POIT_POITask_Street:RegisterPOITaskStreetPhotoDeactiveDelegate(LuaObject, Callback, ...)
  return self.POITaskStreetPhotoDeactiveDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_POIT_POITask_Street:UnRegisterPOITaskStreetPhotoDeactiveDelegate(BindId)
  self.POITaskStreetPhotoDeactiveDelegate:UnRegister(BindId)
end

function s_BW_POIT_POITask_Street:RegisterPersistentTaskEvent()
  if self.TaskInfoSystem then
    local CreateDelegate = self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate
    local DestroyDelegate = self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy
    self.Handler_Create = CreateDelegate:Register(self, self.ProcessEventStart)
    self.Handler_Destroy = DestroyDelegate:Register(self, self.ProcessEventEnd)
  end
end

function s_BW_POIT_POITask_Street:UnRegisterPersistentTaskEvent()
  if self.TaskInfoSystem ~= nil and nil ~= self.Handler_Create then
    self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.Handler_Create)
    self.Handler_Create = nil
  end
  if self.TaskInfoSystem ~= nil and nil ~= self.Handler_Destroy then
    self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.Handler_Destroy)
    self.Handler_Destroy = nil
  end
end

function s_BW_POIT_POITask_Street:OpenStreetPhotoGroup(photoImg, ActivePhotoUI)
  local imgID = math.tointeger(photoImg) or 0
  self:StartSystem(imgID)
  _SP.Logger.LogFormat("s_BW_POIT_POITask_Street:OpenStreetPhotoGroup, PhotoImgID: %q", imgID)
end

function s_BW_POIT_POITask_Street:StartSystem(photoImg)
  local GameplaySystemDispatcher = _SP.ModuleManager:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    local params = {ImgID = photoImg}
    GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.POITaskStreet, params)
    _SP.Logger.Log("s_BW_POIT_POITask_Street:StartSystem, PushRequest")
  end
end

function s_BW_POIT_POITask_Street:ProcessEventStart(ConfigData)
  if ConfigData.SystemType == self.SystemType.TaskStreetPhoto then
    local ActivePOITaskID = self.POITaskSystem:GetCurActivePOITaskID()
    if ConfigData.TaskID == nil or ActivePOITaskID ~= ConfigData.TaskID or nil == ConfigData.ObjectParam or tonumber(ConfigData.ObjectParam) > 0 then
    end
  end
end

function s_BW_POIT_POITask_Street:ProcessEventEnd(ConfigData, _bFromUnInitialize)
  if ConfigData.SystemType == self.SystemType.TaskStreetPhoto then
    local StreetRestorationPopupModule = _SP.ModuleManager:GetSubModule("StreetRestorationPopup")
    if StreetRestorationPopupModule then
      StreetRestorationPopupModule:ExitStreetRestorationPopupUISystem()
    end
    self.ImgID = 0
    self.POITaskStreetPhotoDeactiveDelegate:Broadcast()
    _SP.Logger.Log("s_BW_POIT_POITask_Street:ProcessEventEnd")
  end
end

function s_BW_POIT_POITask_Street:OpenStreetHUDGroup(ObjectParam)
  local ImgID = math.tointeger(ObjectParam) or 0
  self.ImgID = ImgID
  if self.TaskStreetPhotoHandle then
    self:DeActivePoiStreetRestorationSystem()
  end
  _SP.SystemFunctionController:SwitchFloatingGroup("StreetRestorationPopup", "StreetRestorationPopup", {
    ImgID = self.ImgID,
    bFromStreetRestorationMain = true
  }, false)
end

function s_BW_POIT_POITask_Street:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  OutActivePrepareParams.PlayFadeIn = false
  OutActivePrepareParams.EnterWorldState = UE.EWorldState.EWS_UISystem
  OutActivePrepareParams.RequestGamePause = _SP.CommonDefine.PauseGameReason.UISystem
end

function s_BW_POIT_POITask_Street:OnGameSystemActiveStart(Params)
  self.TaskStreetPhotoHandle = true
  self.ImgID = math.tointeger(Params[1].ImgID) or 0
  _SP.SystemFunctionController:SwitchFloatingGroup("StreetRestorationUI", "StreetRestorationUI", {
    ImgID = self.ImgID
  }, false)
end

function s_BW_POIT_POITask_Street:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  _SP.Logger.Log("s_CSM_SRUI_MainSystem:OnGameSystemDeActivePrepare")
  OutDeActivePrepareParams.PlayFadeIn = false
  OutDeActivePrepareParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
  OutDeActivePrepareParams.CancelGamePause = _SP.CommonDefine.PauseGameReason.UISystem
end

function s_BW_POIT_POITask_Street:OnGameSystemDeActiveStart(Params)
  _SP.Logger.Log("s_CSM_SRUI_MainSystem:OnGameSystemDeActiveStart")
  self.GameplaySystemHandle:OnSystemDeActiveFinished()
end

function s_BW_POIT_POITask_Street:DeActivePoiStreetRestorationSystem()
  _SP.Logger.Log("s_BW_POIT_POITask_Street:DeActivePoiStreetRestorationSystem")
  self.TaskStreetPhotoHandle = false
  self.GameplaySystemHandle:OnSystemActiveFinished()
  self.GameplaySystemHandle:TryExit()
end

function s_BW_POIT_POITask_Street:OnGroupSwitchFinish(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
  if "GameplaySystemDispatcher" ~= SystemFunctionGroup_From then
    return
  end
  self.TaskStreetPhotoHandle = false
  self:OpenStreetHUDGroup(self.ImgID)
  if self.SwitchFinishHandle then
    _SP.SystemFunctionController:UnRegisterSwitchFinishDelegate(self.SwitchFinishHandle)
    self.SwitchFinishHandle = nil
  end
end

function s_BW_POIT_POITask_Street:IsStreetPhotoActive(ImgID)
  return self.ImgID == ImgID
end

function s_BW_POIT_POITask_Street:BackToMainUI()
  local StreetRestorationPopupModule = self:GetOtherSubModule("StreetRestorationPopup")
  if StreetRestorationPopupModule then
    return
  end
  if self.ImgID and self.ImgID > 0 then
    self:OpenStreetHUDGroup(self.ImgID)
  end
end

return s_BW_POIT_POITask_Street

local s_CSM_SRPUI_MainSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SRPUI_MainSystem:OnConstruct(waitingList)
end

function s_CSM_SRPUI_MainSystem:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.StreetRestorationPopup,
    WidgetName = "UMG_StreetRestoration_Popup"
  })
  self.bWaitToClose = false
  self.UIControllerSubModule = self:GetOtherSubModule("CommonUISubModule")
  if not self.UIControllerSubModule then
    _SP.Logger.LogWarn("s_CSM_BP_BottomPopup: UIControllerSubModule is nil")
    return
  end
  self.Bind_OnMainUIDeActive = self.UIControllerSubModule.Delegate_OnMainUIDeActive:Register(self, self.OnMainUIDeactive)
end

function s_CSM_SRPUI_MainSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_SRPUI_MainSystem:OnActive()
end

function s_CSM_SRPUI_MainSystem:OnClear(waitingList)
end

function s_CSM_SRPUI_MainSystem:OnUnInitialize()
  if self.UIControllerSubModule then
    self.UIControllerSubModule.Delegate_OnMainUIDeActive:UnRegister(self.Bind_OnMainUIDeActive)
  end
end

function s_CSM_SRPUI_MainSystem:OnSystemFunctionActive(Params, SystemFunctionType)
  local ParamsVars = Params.ActiveParams.StreetRestorationPopup
  if not ParamsVars then
    _SP.Logger.Log("s_CSM_SRPUI_MainSystem:OnSystemFunctionActive Params invalid")
    self:TryExitSystem()
    return
  end
  self.ImgID = ParamsVars.ImgID or -1
  self.bFromStreetRestorationMain = ParamsVars.bFromStreetRestorationMain
  if self.ImgID < 0 then
    _SP.Logger.LogWarn("s_CSM_SRPUI_MainSystem:OnSystemFunctionActive ParamsVars.ImgID < 0, Now is Test or error")
  end
  self.ParentSubModule:OpenWidget("UMG_StreetRestoration_Popup")
end

function s_CSM_SRPUI_MainSystem:GetImgPath()
  if self.ImgID < 0 then
    return "/Game/UI/Common/Atlas/Icon/GuideTips/GuideTips_Bg_Img.GuideTips_Bg_Img"
  end
  local StreetRestorationRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_StreetRestorationPhoto, self.ImgID)
  if not StreetRestorationRow then
    _SP.Logger.LogCfgError("C_StreetRestorationPhoto", self.ImgID, nil, "s_CSM_SRPUI_MainSystem:OnSystemFunctionActive, StreetRestorationRow:%d invalid", self.ImgID)
    self:TryExitSystem()
    return
  end
  return StreetRestorationRow.SmallIconPath
end

function s_CSM_SRPUI_MainSystem:OpenStreetRestorationMainUI()
  _SP.SystemFunctionController:SwitchMutexGroup("StreetRestorationUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "StreetRestorationUI", {
    ImgID = self.ImgID
  })
end

function s_CSM_SRPUI_MainSystem:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_CSM_SRPUI_MainSystem:IsFromStreetRestorationMain()
  return self.bFromStreetRestorationMain
end

function s_CSM_SRPUI_MainSystem:CloseStreetRestorationPopupUIWidget()
  local LuaController = self.ViewModel:GetWidgetLuaObject("UMG_StreetRestoration_Popup")
  if LuaController then
    LuaController:PlayNormalOutAnim()
  end
end

function s_CSM_SRPUI_MainSystem:OnMainUIDeactive()
  if self.bWaitToClose then
    self:TryExitSystem()
  end
end

function s_CSM_SRPUI_MainSystem:IsWaitToClose()
  return self.bWaitToClose
end

function s_CSM_SRPUI_MainSystem:SetWaitToClose(bWaitToClose)
  self.bWaitToClose = bWaitToClose
end

return s_CSM_SRPUI_MainSystem

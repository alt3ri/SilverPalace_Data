local s_CSM_SRUI_MainSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SRUI_MainSystem:OnConstruct(waitingList)
end

function s_CSM_SRUI_MainSystem:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.StreetRestorationUI,
    AudioID = 0,
    WidgetName = "UMG_StreetRestoration_Main"
  })
  self.POIStreetTaskSystem = self:GetOtherSubModule("POITaskModule")
end

function s_CSM_SRUI_MainSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_SRUI_MainSystem:OnActive()
end

function s_CSM_SRUI_MainSystem:OnClear(waitingList)
end

function s_CSM_SRUI_MainSystem:OnUnInitialize()
  if self.CharacterChangePOITaskHandle then
    self.POIStreetTaskSystem:UnRegisterPOITaskStreetPhotoDeactiveDelegate(self.CharacterChangePOITaskHandle)
    self.CharacterChangePOITaskHandle = nil
  end
  self.Deactiv = false
end

function s_CSM_SRUI_MainSystem:OnSystemFunctionActive(Params, WaitingList)
  local ParamsVars = Params.ActiveParams.StreetRestorationUI
  if not ParamsVars then
    _SP.Logger.Log("s_CSM_SRUI_MainSystem:OnSystemFunctionActive Params invalid")
    self:TryExitSystem()
    return
  end
  self.ImgID = ParamsVars.ImgID or -1
  if self.ImgID < 0 then
    _SP.Logger.LogWarn("s_CSM_SRUI_MainSystem:OnSystemFunctionActive ParamsVars.ImgID < 0, Now is Test or error")
  end
  self.Deactiv = false
  self.ParentSubModule:OpenWidget("UMG_StreetRestoration_Main")
end

function s_CSM_SRUI_MainSystem:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_CSM_SRUI_MainSystem:OpenStreetRestorationPopupUI()
  if not self.POIStreetTaskSystem then
    self.POIStreetTaskSystem = self:GetOtherSubModule("POITaskModule")
  end
  if self.POIStreetTaskSystem then
    if self.POIStreetTaskSystem:IsStreetPhotoActive(self.ImgID) == false then
      return
    end
    self.POIStreetTaskSystem:OpenStreetHUDGroup(self.ImgID)
  end
end

function s_CSM_SRUI_MainSystem:GetImgPath()
  if self.ImgID < 0 then
    return "/Game/UI/Common/Atlas/Icon/GuideTips/GuideTips_Bg_Img.GuideTips_Bg_Img"
  end
  local StreetRestorationRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_StreetRestorationPhoto, self.ImgID)
  if not StreetRestorationRow then
    _SP.Logger.LogCfgError("C_StreetRestorationPhoto", self.ImgID, nil, "s_CSM_SRUI_MainSystem:OnSystemFunctionActive, StreetRestorationRow:%d invalid", self.ImgID)
    return
  end
  return StreetRestorationRow.IconPath
end

return s_CSM_SRUI_MainSystem

local lt_CSM_PUI_ControllerBase = {}

function lt_CSM_PUI_ControllerBase:Release()
  self.ParentSystem:ClearControllerByID(self.ID)
end

function lt_CSM_PUI_ControllerBase:OnConstruct_Extend(...)
end

function lt_CSM_PUI_ControllerBase:OnDestruct_Extend()
end

function lt_CSM_PUI_ControllerBase:OnInputDeviceChanged(InputDeviceType)
end

function lt_CSM_PUI_ControllerBase:OnConstruct(ID, WidgetBP, ParentSystem, ...)
  self.WidgetBP = WidgetBP
  self.ID = ID
  self.ParentSystem = ParentSystem
  self.ViewModel = self.ParentSystem.ViewModel
  self.IconImage_LoadHandleList = {}
  self.bNeedCheckInputDevice = false
  self:OnConstruct_Extend(...)
end

function lt_CSM_PUI_ControllerBase:OnDestruct()
  self:OnDestruct_Extend()
  for _, handle in pairs(self.IconImage_LoadHandleList) do
    self.ParentSystem:ReleaseHandle(handle)
  end
  self.IconImage_LoadHandleList = {}
end

function lt_CSM_PUI_ControllerBase:GetOtherSubModule(SubModuleName)
  return self.ParentSystem:GetOtherSubModule(SubModuleName)
end

function lt_CSM_PUI_ControllerBase:LoadIcon(IconPath, LuaObject, Callback, ...)
  self.IconImage_LoadHandleList[#self.IconImage_LoadHandleList + 1] = self.ParentSystem:LoadIcon(IconPath, LuaObject, Callback, ...)
end

function lt_CSM_PUI_ControllerBase:LoadIconList(IconPathList, LuaObject, Callback, ...)
  self.IconImage_LoadHandleList[#self.IconImage_LoadHandleList + 1] = self.ParentSystem:LoadIconList(IconPathList, LuaObject, Callback, ...)
end

function lt_CSM_PUI_ControllerBase:OnLoadedIcon(Texture, UImage)
  if not Texture then
    return
  end
  if not UImage or not UImage.SetBrushFromTexture then
    return
  end
  UImage:SetBrushFromTexture(Texture)
end

return lt_CSM_PUI_ControllerBase

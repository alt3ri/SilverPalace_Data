local SM_Common_VehicleSkinUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContentUI)
SM_Common_VehicleSkinUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_VehicleSkinUI/SMC_Common_VehicleSkinUI"):New()
SM_Common_VehicleSkinUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_VehicleSkinUI/SL_Common_VehicleSkinUI"):New()

function SM_Common_VehicleSkinUI:OnConstruct(MainModuleConfig)
end

function SM_Common_VehicleSkinUI:OnInitialize(MainModuleConfig)
  self:SetTabWidgetName("UMG_VehicleSkinUI_Main")
end

function SM_Common_VehicleSkinUI:OnUnInitialize()
end

function SM_Common_VehicleSkinUI:OnTabInitialize(tab_current, tab_before, waiting_list)
  self:ApplyVehicleIDFromCustomData(tab_current.CustomData)
end

function SM_Common_VehicleSkinUI:OnTabCustomData(tab_content, custom_data)
  self:ApplyVehicleIDFromCustomData(custom_data)
end

function SM_Common_VehicleSkinUI:ApplyVehicleIDFromCustomData(custom_data)
  if type(custom_data) ~= "table" then
    return
  end
  local VehicleType = custom_data.VehicleType
  if nil == VehicleType then
    return
  end
  local skinSystem = self:GetSubModuleSystem("SkinSystem")
  if nil == skinSystem then
    _SP.Logger.LogWarn("SM_Common_VehicleSkinUI:ApplyVehicleIDFromCustomData: SkinSystem is nil")
    return
  end
  skinSystem:SetSingleItemPreview(custom_data.bSingleItemPreview == true, custom_data.VehicleSkinID)
  skinSystem:SetCurrentVehicleType(VehicleType)
  local VehicleSkinID = custom_data.VehicleSkinID
  if VehicleSkinID then
    skinSystem:SetCurrentVehicleID(VehicleSkinID)
  end
  skinSystem:SetTabIndex(custom_data.SortWeight)
end

function SM_Common_VehicleSkinUI:OnTabUnInitialize(tab_current, tab_next)
end

function SM_Common_VehicleSkinUI:GetTabSwitchParams(tab_data)
  local SkinSystem = self.SubSystems.SkinSystem
  if SkinSystem and SkinSystem:IsSingleItemPreview() then
    return nil
  end
  if SkinSystem and SkinSystem.GetSelectSkinIndex then
    return SkinSystem:GetSelectSkinIndex()
  end
  return nil
end

function SM_Common_VehicleSkinUI:GetMainFrameModule()
  return self:GetTabContainer()
end

return SM_Common_VehicleSkinUI

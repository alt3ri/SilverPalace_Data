local c_UMG_Ride_HUD_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Ride_HUD_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RideStaminaProgress_Ground = _SP.CommonDefine.WidgetLuaBindingType.float,
    RideDriftProgress = _SP.CommonDefine.WidgetLuaBindingType.float,
    WidgetSwitcher_DriftLevel = _SP.CommonDefine.WidgetLuaBindingType.int32,
    DriftVis = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Ride_HUD_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Ride_HUD_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Ride_HUD_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Ride_HUD_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Ride_HUD_Base:OnShow Please override this function on Controller")
end

function c_UMG_Ride_HUD_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Ride_HUD_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Ride_HUD_Base

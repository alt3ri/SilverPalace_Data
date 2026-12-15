local c_UMG_Ride_FlyingHorse_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Ride_FlyingHorse_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Bg_HighLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Ride_FlyingHorse_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Ride_FlyingHorse_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Ride_FlyingHorse_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Ride_FlyingHorse_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Ride_FlyingHorse_Base:OnShow Please override this function on Controller")
end

function c_UMG_Ride_FlyingHorse_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Ride_FlyingHorse_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Ride_FlyingHorse_Base

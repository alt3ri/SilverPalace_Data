local c_UMG_WP_HilbertHotelExploreHUD_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_HilbertHotelExploreHUD_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HUD_Team_AvatarSlot_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HUD_Team_AvatarSlot_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HUD_Team_Img_Line_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HUD_Team_AvatarSlot_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HUD_Team_Img_Line_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HUD_Team_AvatarSlot_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WP_HilbertHotelExploreHUD_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_HilbertHotelExploreHUD_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertHotelExploreHUD_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_HilbertHotelExploreHUD_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertHotelExploreHUD_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_HilbertHotelExploreHUD_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertHotelExploreHUD_Base:OnHidden Please override this function on Controller")
end

return c_UMG_WP_HilbertHotelExploreHUD_Base

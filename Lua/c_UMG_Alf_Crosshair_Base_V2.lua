local c_UMG_Alf_Crosshair_Base_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Alf_Crosshair_Base_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CrosshairPanelVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairSGVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairFTVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBarVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_ClipHight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BulletBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    image_FrontSight_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    image_FrontSight_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    image_FrontSight_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    image_FrontSight_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    image_CenterPoint_Circle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Alf_Crosshair_Base_V2:OnInitialize Please override this function on Controller")
end

function c_UMG_Alf_Crosshair_Base_V2:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Alf_Crosshair_Base_V2:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Alf_Crosshair_Base_V2:OnShow()
  _SP.Logger.LogWarn("c_UMG_Alf_Crosshair_Base_V2:OnShow Please override this function on Controller")
end

function c_UMG_Alf_Crosshair_Base_V2:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Alf_Crosshair_Base_V2:OnHidden Please override this function on Controller")
end

return c_UMG_Alf_Crosshair_Base_V2

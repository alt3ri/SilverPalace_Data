local c_UMG_Common_Tips_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Tips_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UniFallView_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Tips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_Tips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_Tips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_Common_Tips_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_Tips_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_Tips_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_Tips_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_Tips_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_Tips_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_Tips_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_Tips_Base:BindEvent_UniFallView_Tips_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Common_Tips_Base:BindEvent_UniFallView_Tips_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Common_Tips_Base:BindEvent_UniFallView_Tips_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Common_Tips_Base:BindEvent_UniFallView_Tips_BP_OnEntryReleased Please override this function on Controller")
end

return c_UMG_Common_Tips_Base

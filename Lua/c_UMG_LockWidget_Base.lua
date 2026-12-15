local c_UMG_LockWidget_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_LockWidget_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_HardLock01_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    SoftLock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_HardLockUp_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_HardLockdown_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_SoftLock01_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    HardLock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_LockWidget_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_LockWidget_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_LockWidget_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_LockWidget_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_LockWidget_Base:OnShow Please override this function on Controller")
end

function c_UMG_LockWidget_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_LockWidget_Base:OnHidden Please override this function on Controller")
end

return c_UMG_LockWidget_Base

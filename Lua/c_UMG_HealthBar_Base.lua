local c_UMG_HealthBar_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HealthBar_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Red_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Red_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Green_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Green_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_White_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Hit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Health_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CanvasPanel_Shield_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Shield_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_ShieldBorder_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_HealthBar_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_HealthBar_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_HealthBar_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_HealthBar_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_HealthBar_Base:OnShow Please override this function on Controller")
end

function c_UMG_HealthBar_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_HealthBar_Base:OnHidden Please override this function on Controller")
end

return c_UMG_HealthBar_Base

local c_UMG_Track_Start_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Track_Start_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Des_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Des_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Track_Start_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Track_Start_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Track_Start_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Track_Start_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Track_Start_Base:OnShow Please override this function on Controller")
end

function c_UMG_Track_Start_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Track_Start_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Track_Start_Base

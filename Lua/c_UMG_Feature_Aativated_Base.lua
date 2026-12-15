local c_UMG_Feature_Aativated_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Feature_Aativated_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Open_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_SkipText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichText_OperateText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Open_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Feature_Aativated_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Feature_Aativated_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Feature_Aativated_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Feature_Aativated_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Feature_Aativated_Base:OnShow Please override this function on Controller")
end

function c_UMG_Feature_Aativated_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Feature_Aativated_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Feature_Aativated_Base:BindEvent_Btn_Tips_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Feature_Aativated_Base:BindEvent_Btn_Tips_OnClicked Please override this function on Controller")
end

return c_UMG_Feature_Aativated_Base

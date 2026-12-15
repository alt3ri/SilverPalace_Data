local c_UMG_Track_Progress_New_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Track_Progress_New_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Pro_Time_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Time_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Track_Progress_New_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Track_Progress_New_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Track_Progress_New_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Track_Progress_New_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Track_Progress_New_Base:OnShow Please override this function on Controller")
end

function c_UMG_Track_Progress_New_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Track_Progress_New_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Track_Progress_New_Base

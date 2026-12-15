local c_UMG_Skills_MouseKey_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Skills_MouseKey_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_01_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_01_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_02_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Hold_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Spacer_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Skills_MouseKey_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Skills_MouseKey_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Skills_MouseKey_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Skills_MouseKey_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Skills_MouseKey_Base:OnShow Please override this function on Controller")
end

function c_UMG_Skills_MouseKey_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Skills_MouseKey_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Skills_MouseKey_Base

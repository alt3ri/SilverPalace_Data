local c_UMG_Socialization_MainFrame_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Socialization_MainFrame_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Tab_Primary_Moblie_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerbBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerbBg_CanvasPanel_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerbBg_CanvasPanel_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerbFg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Socialization_MainFrame_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Socialization_MainFrame_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Socialization_MainFrame_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Socialization_MainFrame_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Socialization_MainFrame_Base:OnShow Please override this function on Controller")
end

function c_UMG_Socialization_MainFrame_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Socialization_MainFrame_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Socialization_MainFrame_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Socialization_MainFrame_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Socialization_MainFrame_Base

local c_UMG_WP_HilbertGemCard_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_HilbertGemCard_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Flip_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_Gem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Flip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Decoration_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_GemBg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Input_FocusList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_FocusList_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_FocusList_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_MainLink_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Verso_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Input_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_LinkBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Link_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Bonous_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Cost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WP_HilbertGemCard_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_HilbertGemCard_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertGemCard_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_HilbertGemCard_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertGemCard_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_HilbertGemCard_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertGemCard_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WP_HilbertGemCard_Base:BindEvent_UniFallView_List_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertGemCard_Base:BindEvent_UniFallView_List_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_WP_HilbertGemCard_Base:BindEvent_Button_MainLink_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertGemCard_Base:BindEvent_Button_MainLink_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertGemCard_Base:BindEvent_Btn_Link_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertGemCard_Base:BindEvent_Btn_Link_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_WP_HilbertGemCard_Base

local c_UMG_Dungeon_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Dungeon_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Double_ButtonText_Enable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Double_ButtonText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Double_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Single_ButtonText_Enable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Single_ButtonText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Abandon_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Single_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Single_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Single_ButtonText_Enable_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Double_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Double_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Double_ButtonText_Enable_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_SingleIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_DoubleIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  _SP.Logger.LogWarn("c_UMG_Dungeon_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Dungeon_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Dungeon_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_Dungeon_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Dungeon_Popup_Base:BindEvent_Button_Close_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Popup_Base:BindEvent_Button_Close_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_Dungeon_Popup_Base:BindEvent_Btn_Abandon_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Popup_Base:BindEvent_Btn_Abandon_Button_OnClicked Please override this function on Controller")
end

function c_UMG_Dungeon_Popup_Base:BindEvent_Btn_Single_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Popup_Base:BindEvent_Btn_Single_Button_OnClicked Please override this function on Controller")
end

function c_UMG_Dungeon_Popup_Base:BindEvent_Btn_Double_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Popup_Base:BindEvent_Btn_Double_Button_OnClicked Please override this function on Controller")
end

return c_UMG_Dungeon_Popup_Base

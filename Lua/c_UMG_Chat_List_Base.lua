local c_UMG_Chat_List_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Chat_List_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_NotSelect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Style_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_SelectStyleBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_NameBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_PlayerName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Friend_Online_Img_Online_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Friend_Online_Text_Online_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PlayerHead_Img_PlayerHead_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    PlayerHead_Img_Frame_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    PlayerHead_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Fx_Img_SelectStyleBg_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerHead_Overlay_Level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Chat_List_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Chat_List_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Chat_List_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Chat_List_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Chat_List_Base:OnShow Please override this function on Controller")
end

function c_UMG_Chat_List_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Chat_List_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Chat_List_Base

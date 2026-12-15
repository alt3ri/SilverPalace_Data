local c_UMG_SelectGift_ListCard_Character_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SelectGift_ListCard_Character_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RichText_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HB_StarNumber_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_OwnerNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CharacterName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_View_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Select_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_CardCharacter_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_ElementIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  _SP.Logger.LogWarn("c_UMG_SelectGift_ListCard_Character_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SelectGift_ListCard_Character_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_SelectGift_ListCard_Character_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_SelectGift_ListCard_Character_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SelectGift_ListCard_Character_Base:OnShow Please override this function on Controller")
end

function c_UMG_SelectGift_ListCard_Character_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SelectGift_ListCard_Character_Base:OnHidden Please override this function on Controller")
end

function c_UMG_SelectGift_ListCard_Character_Base:BindEvent_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SelectGift_ListCard_Character_Base:BindEvent_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_SelectGift_ListCard_Character_Base:BindEvent_UMG_Btn_View_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SelectGift_ListCard_Character_Base:BindEvent_UMG_Btn_View_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_SelectGift_ListCard_Character_Base

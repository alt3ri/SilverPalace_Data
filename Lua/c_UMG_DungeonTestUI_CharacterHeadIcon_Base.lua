local c_UMG_DungeonTestUI_CharacterHeadIcon_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonTestUI_CharacterHeadIcon_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Rare_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_HeadIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Element_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Txt_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Select_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_CharacterHeadIcon_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_DungeonTestUI_CharacterHeadIcon_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_CharacterHeadIcon_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_DungeonTestUI_CharacterHeadIcon_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_CharacterHeadIcon_Base:OnShow Please override this function on Controller")
end

function c_UMG_DungeonTestUI_CharacterHeadIcon_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_CharacterHeadIcon_Base:OnHidden Please override this function on Controller")
end

function c_UMG_DungeonTestUI_CharacterHeadIcon_Base:BindEvent_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_CharacterHeadIcon_Base:BindEvent_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_DungeonTestUI_CharacterHeadIcon_Base

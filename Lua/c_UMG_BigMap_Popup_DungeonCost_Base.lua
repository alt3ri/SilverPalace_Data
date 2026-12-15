local c_UMG_BigMap_Popup_DungeonCost_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Popup_DungeonCost_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_CostWord_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Cost_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Txt_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Cost_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
  }
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_DungeonCost_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Popup_DungeonCost_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_DungeonCost_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Popup_DungeonCost_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_DungeonCost_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_Popup_DungeonCost_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_DungeonCost_Base:OnHidden Please override this function on Controller")
end

return c_UMG_BigMap_Popup_DungeonCost_Base

local c_UMG_Common_Item_Medium_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Item_Medium_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ItemContent_Img_Bg_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ItemContent_Img_Item_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ItemContent_Overlay_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemContent_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemContent_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Frame_Marked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Common_Item_Medium_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_Item_Medium_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_Item_Medium_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_Item_Medium_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_Item_Medium_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_Item_Medium_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_Item_Medium_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_Item_Medium_Base:BindEvent_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_Item_Medium_Base:BindEvent_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_Common_Item_Medium_Base:BindEvent_ShowTipsBtn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_Item_Medium_Base:BindEvent_ShowTipsBtn_OnClicked Please override this function on Controller")
end

function c_UMG_Common_Item_Medium_Base:BindEvent_Slot_Reduce_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_Item_Medium_Base:BindEvent_Slot_Reduce_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_Common_Item_Medium_Base

local c_UMG_WP_HilbertActivatorBag_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_HilbertActivatorBag_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_DragHover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_3_WidgetSwitcher_Quality_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Avatar_3_Panel_Cost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_3_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_3_Panel_Dot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_3_UMG_WP_HilbertInputHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_3_1_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_3_2_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_3_3_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_2_WidgetSwitcher_Quality_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Avatar_2_Panel_Cost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_2_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_2_Panel_Dot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_2_UMG_WP_HilbertInputHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_2_1_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_2_2_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_2_3_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Deco_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_4_WidgetSwitcher_Quality_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Avatar_4_Panel_Cost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_4_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_4_Panel_Dot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_4_UMG_WP_HilbertInputHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_4_3_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_4_2_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_4_1_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_1_2_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_1_1_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Sw_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Slot_1_3_Img_Activator_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Img_Selected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Head_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AutoSet_Btn_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_1_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ActivatorCard_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ActivatorCard_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bg_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_4_Text_Consume_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_2_Text_Consume_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Avatar_3_Text_Consume_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_3_1_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_Cp_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Img_Drag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_Img_Replace_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AutoSet_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_1_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_2_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_3_3_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_1_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_2_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_2_3_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_3_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_2_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_4_1_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_2_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_1_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_VXCanGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_1_3_VXGet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Btn_DragHover_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Btn_DragHover_OnHovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Btn_DragHover_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Btn_DragHover_OnUnhovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_1_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_1_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_1_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_1_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_1_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_1_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_1_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_1_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_2_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_2_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_2_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_2_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_2_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_2_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_2_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_2_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_3_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_3_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_3_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_3_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_3_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_3_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_3_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_3_3_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_1_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_1_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_1_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_1_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_1_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_1_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_1_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_1_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_2_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_2_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_2_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_2_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_2_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_2_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_2_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_2_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_3_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_3_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_3_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_3_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_3_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_3_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_3_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_2_3_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_3_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_3_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_3_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_3_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_3_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_3_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_3_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_3_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_2_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_2_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_2_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_2_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_2_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_2_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_2_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_2_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_1_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_1_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_1_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_1_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_1_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_1_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_1_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_4_1_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_2_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_2_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_2_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_2_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_2_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_2_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_2_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_2_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_1_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_1_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_1_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_1_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_1_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_1_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_1_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_1_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_3_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_3_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_3_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_3_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_3_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_3_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_3_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Slot_1_3_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_AutoSet_Btn_UMG_Common_CheckBox_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_AutoSet_Btn_UMG_Common_CheckBox_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_AutoSet_Btn_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_AutoSet_Btn_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Btn_Close_Bg_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Btn_Close_Bg_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_UMG_Common_Top_UMG_Common_Close_Btn_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_UMG_Common_Top_UMG_Common_Close_Btn_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Btn_ChangeFocus_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_HilbertActivatorBag_V2_Base:BindEvent_Btn_ChangeFocus_OnClicked Please override this function on Controller")
end

return c_UMG_WP_HilbertActivatorBag_V2_Base

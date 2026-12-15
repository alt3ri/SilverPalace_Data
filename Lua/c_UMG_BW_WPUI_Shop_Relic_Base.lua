local c_UMG_BW_WPUI_Shop_Relic_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPUI_Shop_Relic_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Catalyst_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_ItemInfo_Txt_Details_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_UMG_Common_ItemTooltip_Panel_Text_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_Relic_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BW_WPUI_Shop_Relic_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_Relic_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BW_WPUI_Shop_Relic_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_Relic_Base:OnShow Please override this function on Controller")
end

function c_UMG_BW_WPUI_Shop_Relic_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_Relic_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BW_WPUI_Shop_Relic_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_Relic_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BW_WPUI_Shop_Relic_Base:BindEvent_Btn_Catalyst_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_Relic_Base:BindEvent_Btn_Catalyst_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_BW_WPUI_Shop_Relic_Base

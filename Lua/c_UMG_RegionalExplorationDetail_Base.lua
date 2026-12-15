local c_UMG_RegionalExplorationDetail_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RegionalExplorationDetail_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SubRegionName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExplorationName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExplorationValue = _SP.CommonDefine.WidgetLuaBindingType.FText,
    KeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Entrance_RichText_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Entrance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Item_Reward_75_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Item_Reward_100_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Progress_Reward_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Reward_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    HandleKey_Btn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Entrance_HandleKey_ToTotal_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_RegionalExplorationDetail_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RegionalExplorationDetail_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RegionalExplorationDetail_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RegionalExplorationDetail_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RegionalExplorationDetail_Base:OnShow Please override this function on Controller")
end

function c_UMG_RegionalExplorationDetail_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RegionalExplorationDetail_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RegionalExplorationDetail_Base:BindEvent_Btn_Entrance_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RegionalExplorationDetail_Base:BindEvent_Btn_Entrance_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_RegionalExplorationDetail_Base:BindEvent_Item_Reward_100_Btn_Get_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RegionalExplorationDetail_Base:BindEvent_Item_Reward_100_Btn_Get_OnClicked Please override this function on Controller")
end

function c_UMG_RegionalExplorationDetail_Base:BindEvent_Item_Reward_75_Btn_Get_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RegionalExplorationDetail_Base:BindEvent_Item_Reward_75_Btn_Get_OnClicked Please override this function on Controller")
end

function c_UMG_RegionalExplorationDetail_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RegionalExplorationDetail_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RegionalExplorationDetail_Base:BindEvent_Item_Reward_50_Btn_Get_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RegionalExplorationDetail_Base:BindEvent_Item_Reward_50_Btn_Get_OnClicked Please override this function on Controller")
end

function c_UMG_RegionalExplorationDetail_Base:BindEvent_Button_Page_Pre_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RegionalExplorationDetail_Base:BindEvent_Button_Page_Pre_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RegionalExplorationDetail_Base:BindEvent_Item_Reward_25_Btn_Get_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RegionalExplorationDetail_Base:BindEvent_Item_Reward_25_Btn_Get_OnClicked Please override this function on Controller")
end

function c_UMG_RegionalExplorationDetail_Base:BindEvent_Button_Page_Next_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RegionalExplorationDetail_Base:BindEvent_Button_Page_Next_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_RegionalExplorationDetail_Base

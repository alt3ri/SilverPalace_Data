local c_UMG_HuntFlowUI_Settlement_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HuntFlowUI_Settlement_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Back_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Check_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Tracking_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Title_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BossAvatar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_BossAvatar_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_BossAvatar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NodeConclusion_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NodeConclusion_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NodeConclusion_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_BattleResults_Title_Victory_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BossAvatar_Text_KilledName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BossAvatar_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BossAvatar_Overlay_NormalName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NodeConclusion_Overlay_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NodeConclusion_Overlay_Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BossAvatar_WidgetSwitcher_StateBg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BossAvatar_Img_Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BossAvatar_CanvasPanel_Avatar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Settlement_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_HuntFlowUI_Settlement_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Settlement_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_HuntFlowUI_Settlement_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Settlement_Base:OnShow Please override this function on Controller")
end

function c_UMG_HuntFlowUI_Settlement_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Settlement_Base:OnHidden Please override this function on Controller")
end

function c_UMG_HuntFlowUI_Settlement_Base:BindEvent_Btn_Back_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Settlement_Base:BindEvent_Btn_Back_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_HuntFlowUI_Settlement_Base:BindEvent_Btn_Check_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Settlement_Base:BindEvent_Btn_Check_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_HuntFlowUI_Settlement_Base:BindEvent_Btn_Tracking_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Settlement_Base:BindEvent_Btn_Tracking_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_HuntFlowUI_Settlement_Base

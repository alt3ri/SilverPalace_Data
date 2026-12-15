local c_UMG_GameDungeonSettlementUI_WorldLevel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GameDungeonSettlementUI_WorldLevel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ButtonExit_ButtonText_Enable_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonExit_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPRich_Obtain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTxt_Lv_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonExit_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_GameDungeonSettlementUI_WorldLevel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GameDungeonSettlementUI_WorldLevel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GameDungeonSettlementUI_WorldLevel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GameDungeonSettlementUI_WorldLevel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GameDungeonSettlementUI_WorldLevel_Base:OnShow Please override this function on Controller")
end

function c_UMG_GameDungeonSettlementUI_WorldLevel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GameDungeonSettlementUI_WorldLevel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GameDungeonSettlementUI_WorldLevel_Base:BindEvent_ButtonExit_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GameDungeonSettlementUI_WorldLevel_Base:BindEvent_ButtonExit_Button_OnClicked Please override this function on Controller")
end

return c_UMG_GameDungeonSettlementUI_WorldLevel_Base

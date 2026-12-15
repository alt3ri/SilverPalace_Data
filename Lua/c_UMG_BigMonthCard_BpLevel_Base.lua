local c_UMG_BigMonthCard_BpLevel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_BpLevel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_LevelNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_AllExp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_WeekExp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_LevelNum_New_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_BuyLevel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_BuyLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_BuyLevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_BuyLevelMax_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_BpLevel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_BpLevel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_BpLevel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_BpLevel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_BpLevel_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMonthCard_BpLevel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_BpLevel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMonthCard_BpLevel_Base:BindEvent_Btn_BuyLevel_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_BpLevel_Base:BindEvent_Btn_BuyLevel_OnClicked Please override this function on Controller")
end

return c_UMG_BigMonthCard_BpLevel_Base

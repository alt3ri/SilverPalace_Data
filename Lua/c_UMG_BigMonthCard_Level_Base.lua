local c_UMG_BigMonthCard_Level_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_Level_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HighRankLock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Free_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Pay_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Level_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_Level_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Level_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_Level_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Level_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMonthCard_Level_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Level_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMonthCard_Level_Base:BindEvent_UniFallView_Level_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Level_Base:BindEvent_UniFallView_Level_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_BigMonthCard_Level_Base:BindEvent_UniFallView_Level_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Level_Base:BindEvent_UniFallView_Level_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_BigMonthCard_Level_Base:BindEvent_UniFallView_Level_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Level_Base:BindEvent_UniFallView_Level_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_BigMonthCard_Level_Base:BindEvent_Btn_HighRank_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Level_Base:BindEvent_Btn_HighRank_OnClicked Please override this function on Controller")
end

return c_UMG_BigMonthCard_Level_Base

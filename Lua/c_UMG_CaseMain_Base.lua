local c_UMG_CaseMain_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CaseMain_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ChapterNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChapterName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChapterTypeName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CaseType = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StaticText_0 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SubVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CaseMain_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CaseMain_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CaseMain_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CaseMain_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CaseMain_Base:OnShow Please override this function on Controller")
end

function c_UMG_CaseMain_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CaseMain_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CaseMain_Base:BindEvent_UMG_Common_Top_UMG_Common_Close_Btn_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CaseMain_Base:BindEvent_UMG_Common_Top_UMG_Common_Close_Btn_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_CaseMain_Base:BindEvent_UMG_ClueBoard_Thinking_Btn_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CaseMain_Base:BindEvent_UMG_ClueBoard_Thinking_Btn_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_CaseMain_Base

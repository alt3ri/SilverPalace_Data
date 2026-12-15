local c_UMG_CaseBoardNew_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CaseBoardNew_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Slot_TabPC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_CaseIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_CaseIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTxt_CaseTypeTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_ChapterNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_ChapterNum_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_ChapterName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_ChapterName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CaseBoardNew_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CaseBoardNew_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CaseBoardNew_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CaseBoardNew_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CaseBoardNew_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_CaseBoardNew_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CaseBoardNew_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CaseBoardNew_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CaseBoardNew_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CaseBoardNew_Main_Base

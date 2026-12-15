local c_UMG_ClueBoardNew_SwitchCase_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ClueBoardNew_SwitchCase_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_SwitchCase_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ClueBoardNew_SwitchCase_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_SwitchCase_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ClueBoardNew_SwitchCase_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_SwitchCase_Base:OnShow Please override this function on Controller")
end

function c_UMG_ClueBoardNew_SwitchCase_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_SwitchCase_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ClueBoardNew_SwitchCase_Base:BindEvent_Btn_CloseArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_SwitchCase_Base:BindEvent_Btn_CloseArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_SwitchCase_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_SwitchCase_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_ClueBoardNew_SwitchCase_Base

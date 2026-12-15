local c_UMG_AttributeList_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AttributeList_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  _SP.Logger.LogWarn("c_UMG_AttributeList_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AttributeList_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AttributeList_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_AttributeList_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_AttributeList_Main_Base:BindEvent_UMG_Close_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AttributeList_Main_Base:BindEvent_UMG_Close_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_AttributeList_Main_Base

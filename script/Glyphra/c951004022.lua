--Glyphra Aurora
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	Glyphra.AddLinkProcedure(c,1)
	Glyphra.AddSummonTrigger(c,id,CATEGORY_TOGRAVE,s.target,s.operation,true,EFFECT_FLAG_CARD_TARGET)
	Glyphra.AddExtraZonePlacement(c,id)
end
s.listed_series={Glyphra.SET}
function s.filter(c)
	return c:IsFaceup() and c:IsSetCard(Glyphra.SET) and c:IsSpellTrap()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_REMOVED) and s.filter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_REMOVED,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_REMOVED,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,tp,LOCATION_REMOVED)
end
function s.operation(e,tp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and s.filter(tc) then
		Duel.SendtoGrave(tc,REASON_EFFECT|REASON_RETURN)
	end
end

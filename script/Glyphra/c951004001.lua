--Glyphra Zenith
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	Glyphra.AddLinkProcedure(c,1)
	Glyphra.AddSummonTrigger(c,id,CATEGORY_SEARCH|CATEGORY_TOHAND,
		Glyphra.SearchTarget(s.filter),Glyphra.SearchOperation(s.filter),true)
	Glyphra.AddExtraZonePlacement(c,id)
end
s.listed_series={Glyphra.SET}
function s.filter(c)
	return c:IsSetCard(Glyphra.SET) and c:IsSpellTrap() and c:IsAbleToHand()
end

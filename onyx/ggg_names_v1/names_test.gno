package ggg_names_v1
import ("testing";"chain";"chain/banker";"strings")
var alice=address("g1egtnurppfnh7exvzpwu3nrfyw57lmf4d375rl4")
var bob=address("g1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t")
func reset(){profiles=make(map[address]record);active=make(map[string]address);retired=make(map[string]bool);testing.SetOriginSend(nil);testing.SetOriginSpend(nil)}
func rejects(t *testing.T,f func()){t.Helper();did:=false;defer func(){if recover()!=nil {did=true};if !did {t.Fatal("expected rejection")}}();if revive(f)!=nil {did=true}}
func TestNames(cur realm,t *testing.T){
 reset();testing.SetRealm(testing.NewUserRealm(alice));Register(cross(cur),"Lumiere_1")
 if Owner("LUMIERE_1")!=string(alice){t.Fatal("case index")}
 if !strings.Contains(Lookup(string(alice)),"Lumiere_1"){t.Fatal("lookup")}
 rejects(t,func(){Register(cross(cur),"OtherName")})
 testing.SetRealm(testing.NewUserRealm(bob));rejects(t,func(){Register(cross(cur),"lumiere_1")})
 rejects(t,func(){Rename(cross(cur),"Lumiere_1",1,"Stolen")})
 if Owner("Lumiere_1")!=string(alice){t.Fatal("ownership changed")}
}
func TestMalformed(t *testing.T){for _,n:=range []string{"ab","abcdefghijklmnopq","Admin","SUPPORT_team","a b","abc\u200b","étoile","<script>","hello-abc"}{name:=n;rejects(t,func(){Normalize(name)})};if Normalize("Abc_123")!="abc_123"{t.Fatal("normalization")}}
func TestRegistrationNoPayment(cur realm,t *testing.T){reset();testing.SetRealm(testing.NewUserRealm(alice));testing.SetOriginSend(chain.NewCoins(chain.Coin{Denom:"ugnot",Amount:1}));rejects(t,func(){Register(cross(cur),"HelloGno")});if Owner("HelloGno")!=""{t.Fatal("paid registration mutated")}}
func TestIndirectCall(cur realm,t *testing.T){reset();testing.SetRealm(testing.NewCodeRealm("gno.land/r/attacker/wrapper"));testing.SetOriginSend(chain.NewCoins(chain.Coin{Denom:"ugnot",Amount:renamePrice}));rejects(t,func(){Register(cross(cur),"AttackGno")});rejects(t,func(){Rename(cross(cur),"Old",1,"AttackGno")})}
func TestEphemeralCall(cur realm,t *testing.T){reset();testing.SetRealm(testing.NewCodeRealm("gno.land/r/attacker/run"));testing.SetOriginCaller(alice);testing.SetRealm(testing.NewCodeRealm("gno.land/r/attacker/run"));rejects(t,func(){Register(cross(cur),"Ephemeral")})}
func TestRenameRejectsPayment(cur realm,t *testing.T){reset();testing.SetRealm(testing.NewUserRealm(alice));Register(cross(cur),"Original");for _,coins:=range []chain.Coins{nil,chain.NewCoins(chain.Coin{Denom:"ugnot",Amount:99999999}),chain.NewCoins(chain.Coin{Denom:"ugnot",Amount:100000001}),chain.NewCoins(chain.Coin{Denom:"other",Amount:renamePrice})}{testing.SetOriginSend(coins);rejects(t,func(){Rename(cross(cur),"Original",1,"NewName")});if Owner("Original")!=string(alice)||Owner("NewName")!=""{t.Fatal("partial mutation")}}}
func TestRenameTransferAndHistory(cur realm,t *testing.T){
 reset();testing.SetRealm(testing.NewUserRealm(alice));Register(cross(cur),"Original")
 // testing context credits envelope separately; issue to THIS realm only.
 coins:=chain.NewCoins(chain.Coin{Denom:"ugnot",Amount:renamePrice});testing.SetOriginSend(coins)
 testing.IssueCoins(chain.PackageAddress("gno.land/r/g1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t/ggg_names_v1"),coins)
 before:=banker.NewReadonlyBanker().GetCoin(beneficiary,"ugnot")
 Rename(cross(cur),"Original",1,"NewName")
 if banker.NewReadonlyBanker().GetCoin(beneficiary,"ugnot")-before!=renamePrice{t.Fatal("beneficiary not paid")}
 if Owner("NewName")!=string(alice)||Owner("Original")!=""||Available("Original"){t.Fatal("indexes/retirement")}
 if !strings.Contains(History(string(alice)),"Original"){t.Fatal("history")}
 rejects(t,func(){Rename(cross(cur),"Original",1,"ThirdName")})
}
func TestConsumedEnvelope(cur realm,t *testing.T){reset();testing.SetRealm(testing.NewUserRealm(alice));Register(cross(cur),"Original");coins:=chain.NewCoins(chain.Coin{Denom:"ugnot",Amount:renamePrice});testing.SetOriginSend(coins);testing.SetOriginSpend(coins);rejects(t,func(){Rename(cross(cur),"Original",1,"NoPayment")});if Owner("Original")!=string(alice)||Owner("NoPayment")!=""{t.Fatal("consumed envelope mutated")}}
func TestNoFreeRegistrationAfterRename(cur realm,t *testing.T){
 reset();testing.SetRealm(testing.NewUserRealm(alice));Register(cross(cur),"Original")
 coins:=chain.NewCoins(chain.Coin{Denom:"ugnot",Amount:renamePrice});testing.SetOriginSend(coins);testing.IssueCoins(chain.PackageAddress("gno.land/r/g1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t/ggg_names_v1"),coins)
 Rename(cross(cur),"Original",1,"NewName");testing.SetOriginSend(nil);rejects(t,func(){Register(cross(cur),"FreeAgain")})
 if profiles[alice].revision!=2||Owner("NewName")!=string(alice)||Owner("FreeAgain")!=""{t.Fatal("second registration changed owner record")}
}
func TestNormalizedSameNameDoesNotTransfer(cur realm,t *testing.T){
 reset();testing.SetRealm(testing.NewUserRealm(alice));Register(cross(cur),"Original")
 coins:=chain.NewCoins(chain.Coin{Denom:"ugnot",Amount:renamePrice});testing.SetOriginSend(coins);testing.IssueCoins(chain.PackageAddress("gno.land/r/g1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t/ggg_names_v1"),coins)
 before:=banker.NewReadonlyBanker().GetCoin(beneficiary,"ugnot");rejects(t,func(){Rename(cross(cur),"Original",1,"oRIGINAL")})
 if banker.NewReadonlyBanker().GetCoin(beneficiary,"ugnot")!=before||profiles[alice].revision!=1||profiles[alice].name!="Original"{t.Fatal("same name incurred transfer or mutation")}
}

func TestOldScoreAfterRename(cur realm, t *testing.T) {
 reset()
 testing.SetRealm(testing.NewUserRealm(alice))
 Register(cross(cur), "Aurora_7")
 coins := chain.NewCoins(chain.Coin{Denom:"ugnot", Amount:renamePrice})
 testing.SetOriginSend(coins)
 testing.IssueCoins(chain.PackageAddress("gno.land/r/g1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t/ggg_names_v1"), coins)
 Rename(cross(cur), "Aurora_7", 1, "Nova_7")
 history := History(string(alice))
 // Current spelling with an obsolete revision must still fail.
 before := banker.NewReadonlyBanker().GetCoin(beneficiary, "ugnot")
 testing.SetOriginSend(coins)
 rejects(t, func(){ Rename(cross(cur), "Nova_7", 1, "OtherName") })
 if banker.NewReadonlyBanker().GetCoin(beneficiary, "ugnot") != before || !Available("OtherName") { t.Fatal("stale edit") }
 testing.SetRealm(testing.NewUserRealm(bob))
 testing.SetOriginSend(chain.Coins{})
 rejects(t, func(){ Register(cross(cur), "AURORA_7") })
 if Available("aURORA_7") || Owner("Aurora_7") != "" || Owner("NOVA_7") != string(alice) || profiles[alice].revision != 2 || History(string(alice)) != history { t.Fatal("old score lost its identity") }
}

// Run with @highlightjs/cdn-assets 11.13.0 and esbuild 0.27.4 installed
// in a scratch directory, from that directory. No runtime package manager.
const fs=require("node:fs"),path=require("node:path");
const {buildSync}=require(require.resolve("esbuild",{paths:[process.cwd()]}));
const names=("xml css javascript typescript json markdown rust smalltalk python java go c cpp csharp bash powershell sql yaml ini ruby php swift kotlin lua dockerfile makefile diff graphql scss objectivec dart scala groovy r perl latex plaintext").split(" ");
const imports=['import hljs from "@highlightjs/cdn-assets/es/core.min.js"'];
for(const [i,key] of names.entries()){
  imports.push('import lang'+i+' from "@highlightjs/cdn-assets/es/languages/'+key+'.min.js"');
  imports.push('hljs.registerLanguage("'+key+'",lang'+i+')');
}
imports.push("export default hljs");
const output=buildSync({stdin:{contents:imports.join(";\n"),resolveDir:process.cwd()},bundle:true,
  format:"iife",minify:true,legalComments:"none",globalName:"ProjectSyntax",write:false});
// Escape the PHP grammar's literal tab at end-of-line in the generated template.
const code=output.outputFiles[0].text.replace(/\t(?=\n)/g,"\\t");
if(/<\/script/i.test(code))throw Error("Unsafe inline terminator");
fs.writeFileSync(path.join(__dirname,"highlight.min.js"),code);

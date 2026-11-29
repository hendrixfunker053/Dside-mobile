package funkin.backend;

import animate.FlxAnimateAssets;
using StringTools;

#if (MODS_ALLOWED || ASSET_REDIRECT)
import sys.FileSystem;
#end

/**
 * Connects flixel-animate's asset reader to NightmareVision's asset backend.
 *
 * flixel-animate's default reader only falls back to the filesystem on desktop.
 * NightmareVision supports dynamic mod files on mobile through FunkinAssets,
 * so atlas JSON and spritemap images must use that same backend.
 */
class FlxAnimateAssetBridge
{
    static var installed:Bool = false;

    public static function install():Void
    {
        if (installed) return;
        installed = true;

        FlxAnimateAssets.exists = (path, type) -> FunkinAssets.exists(path, type);
        FlxAnimateAssets.getText = (path) -> getText(path);
        FlxAnimateAssets.getBytes = (path) -> FunkinAssets.getBytes(path);
        FlxAnimateAssets.getBitmapData = (path) -> cast FunkinAssets.getBitmapData(path);
        FlxAnimateAssets.list = (path, type, library, includeSubDirectories) ->
            listFiles(path, includeSubDirectories);
    }

    static function getText(path:String):String
    {
        var content = FunkinAssets.getContent(path);

        // Some older/incomplete BTA exports store only FRT in MD.
        // flixel-animate also reads W, H and BGC when constructing the atlas.
        if (path.endsWith("/Animation.json") || path == "Animation.json")
        {
            try
            {
                var data:Dynamic = haxe.Json.parse(content);
                if (data != null)
                {
                    var md:Dynamic = Reflect.field(data, "MD");
                    if (md == null)
                    {
                        md = {};
                        Reflect.setField(data, "MD", md);
                    }

                    if (Reflect.field(md, "FRT") == null) Reflect.setField(md, "FRT", 24);
                    if (Reflect.field(md, "W") == null) Reflect.setField(md, "W", 1280);
                    if (Reflect.field(md, "H") == null) Reflect.setField(md, "H", 720);
                    if (Reflect.field(md, "BGC") == null) Reflect.setField(md, "BGC", "#FFFFFF");

                    content = haxe.Json.stringify(data);
                }
            }
            catch (e:Dynamic)
            {
                trace('Could not normalize Animate atlas metadata: $path ($e)');
            }
        }

        return content;
    }

    static function listFiles(path:String, includeSubDirectories:Bool):Array<String>
    {
        #if (MODS_ALLOWED || ASSET_REDIRECT)
        if (FileSystem.exists(path) && FileSystem.isDirectory(path))
        {
            var result:Array<String> = [];
            collectFiles(path, path, includeSubDirectories, result);
            return result;
        }
        #end

        var prefix = path;
        if (!prefix.endsWith("/")) prefix += "/";

        return openfl.utils.Assets.list().filter((asset:String) ->
        {
            if (!asset.startsWith(prefix)) return false;
            var relative = asset.substr(prefix.length);
            return includeSubDirectories || !relative.contains("/");
        }).map((asset:String) -> asset.substr(prefix.length));
    }

    #if (MODS_ALLOWED || ASSET_REDIRECT)
    static function collectFiles(directory:String, root:String, recursive:Bool, output:Array<String>):Void
    {
        for (entry in FileSystem.readDirectory(directory))
        {
            var fullPath = directory + "/" + entry;
            if (FileSystem.isDirectory(fullPath))
            {
                if (recursive) collectFiles(fullPath, root, recursive, output);
            }
            else
            {
                output.push(fullPath.substr(root.length + 1));
            }
        }
    }
    #end
}

class Target < ISM::Software

    def prepare
        super

        replaceFileText(path:       "#{buildPath}configure",
                        text:       "OS_CFLAGS=\"-D_XOPEN_SOURCE=500\"",
                        newText:    "OS_CFLAGS=\"-D_XOPEN_SOURCE=600\"")
    end
    
    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr      \
                                 --sysconfdir=/etc   \
                                 --localstatedir=/var",
                     path: buildPath)
    end
    
    def build
        super

        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)
    end

end

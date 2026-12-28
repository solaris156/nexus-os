/* RG40XX H hotkey daemon; imported from solaris156/rg40xxh-os. */
#include <dirent.h>
#include <fcntl.h>
#include <linux/input.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#define MAX_DEVS 16
#define BL_DIR "/sys/class/backlight"
static int menu_down, start_down;
static struct timespec combo_start;
static void run(const char *cmd){char buf[512];int rc;snprintf(buf,sizeof(buf),"%s >/dev/null 2>&1 &",cmd);rc=system(buf);if(rc==-1)perror("hotkeyd: system");}
static void brightness_step(int dir){DIR*d=opendir(BL_DIR);struct dirent*e;char path[320];FILE*f;int max=0,cur=0,step;if(!d)return;while((e=readdir(d))){if(e->d_name[0]=='.')continue;snprintf(path,sizeof(path),BL_DIR "/%s/max_brightness",e->d_name);if(!(f=fopen(path,"r")))continue;if(fscanf(f,"%d",&max)!=1)max=0;fclose(f);snprintf(path,sizeof(path),BL_DIR "/%s/brightness",e->d_name);if(!(f=fopen(path,"r")))continue;if(fscanf(f,"%d",&cur)!=1)cur=0;fclose(f);step=max/10>0?max/10:1;cur+=dir*step;if(cur<step)cur=step;if(cur>max)cur=max;if((f=fopen(path,"w"))){fprintf(f,"%d\n",cur);fclose(f);}if((f=fopen("/userdata/system/.brightness","w"))){fprintf(f,"%d\n",cur);fclose(f);}break;}closedir(d);}
static void volume_step(int dir){run(dir>0?"/usr/bin/rg40xxh-volume up":"/usr/bin/rg40xxh-volume down");}
static int open_devices(struct pollfd*fds){DIR*d=opendir("/dev/input");struct dirent*e;char path[288];int n=0;if(!d)return 0;while((e=readdir(d))&&n<MAX_DEVS){if(strncmp(e->d_name,"event",5))continue;snprintf(path,sizeof(path),"/dev/input/%s",e->d_name);fds[n].fd=open(path,O_RDONLY|O_NONBLOCK);if(fds[n].fd<0)continue;fds[n].events=POLLIN;n++;}closedir(d);return n;}
static long ms_since(const struct timespec*t){struct timespec now;clock_gettime(CLOCK_MONOTONIC,&now);return(now.tv_sec-t->tv_sec)*1000+(now.tv_nsec-t->tv_nsec)/1000000;}
static void handle(const struct input_event*ev){if(ev->type!=EV_KEY)return;switch(ev->code){case BTN_MODE:menu_down=ev->value!=0;break;case BTN_START:start_down=ev->value!=0;if(menu_down&&ev->value==1)clock_gettime(CLOCK_MONOTONIC,&combo_start);break;case KEY_VOLUMEUP:case KEY_VOLUMEDOWN:if(ev->value==0)break;if(menu_down)brightness_step(ev->code==KEY_VOLUMEUP?1:-1);else volume_step(ev->code==KEY_VOLUMEUP?1:-1);break;case KEY_POWER:if(ev->value==1)run("/usr/bin/rg40xxh-suspend");break;}if(menu_down&&start_down&&ms_since(&combo_start)>=2000){run("/usr/bin/rg40xxh-killemu");start_down=0;}}
int main(void){struct pollfd fds[MAX_DEVS];struct input_event ev;int n,i;for(;;){n=open_devices(fds);if(n==0){sleep(2);continue;}for(;;){int lost=0;if(poll(fds,n,1000)<0)break;for(i=0;i<n;i++){if(fds[i].revents&(POLLERR|POLLHUP|POLLNVAL))lost=1;if(!(fds[i].revents&POLLIN))continue;while(read(fds[i].fd,&ev,sizeof(ev))==sizeof(ev))handle(&ev);}if(menu_down&&start_down&&ms_since(&combo_start)>=2000){run("/usr/bin/rg40xxh-killemu");start_down=0;}if(lost)break;}for(i=0;i<n;i++)close(fds[i].fd);}}

# Rlease a variant of TMS scripts for publication

To protect the internal code used in the B1N TMS targeting pipeline, we need to release a modified version of the code with certain internal functions compiled. This README provides instructions on how to make the release version of the code.

## Request access to TMS core private code repo

The TMS core private code repo is here:

https://github.com/YeoPrivateLab/TMS_scripts_private

Please contact Ruby Kong (roo.cone@gmail.com) to grant you access to this repo.

## Fork repo

You should fork the main branch of the TMS_scripts_private repo to a new repo under YeoPrivateLab. You can name the new repo as `<Lastname><year>_<prefix>_private`, for example, `Kong2026_TMSTree_private`. I will use this example in the following instructions.

+ Click the "Fork" button on the top right corner of the TMS_scripts_private repo page. And click "Create a new fork":
<img width="1085" height="192" alt="Image" src="https://github.com/user-attachments/assets/6706c96b-3d59-439a-b458-90396c7f420a" />

+ Choose **Owner** as `YeoPrivateLab`, **Repository name** as `<Lastname><year>_<prefix>_private`. Insert enough **Description** for the new repo, e.g., "Private repo for <Lastname><year> TMS scripts". Then click "Create fork". Make sure you tick `Copy the main branch only`:
<img width="731" height="554" alt="Image" src="https://github.com/user-attachments/assets/f9ea891b-ed50-4073-b796-6fe1114514bd" />

After the forking is done, you will be redirected to the new repo page:
https://github.com/YeoPrivateLab/Kong2026_TMSTree_private


## Setup remote and branch

+ Clone the forked repo to your local machine:

Go to your prefered directory on your local machine, and do git clone:

```
git clone git@github.com:YeoPrivateLab/Kong2026_TMSTree_private.git
```

+ Setup upstream remote to point to the main TMS_scripts_private repo:

```
cd Kong2026_TMSTree_private
git remote add upstream git@github.com:YeoPrivateLab/TMS_scripts_private.git
git fetch upstream
```
After that check the remote:

```
git remote -v
```
You should see something like this:

```
origin	git@github.com:YeoPrivateLab/Kong2026_TMSTree_private.git (fetch)
origin	git@github.com:YeoPrivateLab/Kong2026_TMSTree_private.git (push)
upstream	git@github.com:YeoPrivateLab/TMS_scripts_private.git (fetch)
upstream	git@github.com:YeoPrivateLab/TMS_scripts_private.git (push)
```

+ Create a develop branch for making changes:

```
git checkout -b develop
```

+ Now you are ready to make changes to the code in the `develop` branch.

## Making changes and updating forked repo

+ After making changes, you can commit and push the changes to your forked repo:

```
git add .
git commit -m "Your commit message"
git push origin develop
```

+ If you need to update your forked repo with the latest changes from the main TMS_scripts_private repo, you can do:

```
git checkout main
git fetch upstream
git merge upstream/main
git push origin main
```

If you also need to incorporate the latest changes into your develop branch, you can do, please be cautious of potential merge conflicts:

```
git checkout develop
git rebase main
```

## Compiling internal functions
+ Once you have made all the necessary changes to the code, you need to compile internal functions `CBIG_TMS_MSHBM_target_scalp.m` and `CBIG_TMS_M1_target_scalp.m` before releasing the code. 

+ Make sure you are at the `develop` branch:

```
git checkout develop
```

+ Open MATLAB, navigate to the directory where `B1N_tms_FC_target.m` is located. Use the following command to compile the script:

```
mcc -m B1N_tms_FC_target.m
```

Once the compilation is done, you will see a new file `B1N_tms_FC_target` (without the `.m` extension) in the same directory. This is the compiled version of the script. Delete the following files:
- B1N_tms_FC_target.m
- CBIG_TMS_MSHBM_target_scalp.m
- CBIG_TMS_M1_target_scalp.m

And mcc-related files generated during compilation:
- mccExcludedFiles.log
- requiredMCRProducts.txt
- run_B1N_tms_FC_target.sh
- readme.txt

run `git status` to make sure only the compiled file `B1N_tms_FC_target` is present. And the internal functions are removed. For example, the output of `git status` should look like this:
```
On branch develop
Changes not staged for commit:
  (use "git add/rm <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
	deleted:    CBIG_TMS_M1_target_scalp.m
	deleted:    CBIG_TMS_MSHBM_target_scalp.m

Untracked files:
  (use "git add <file>..." to include in what will be committed)
	B1N_tms_FC_target
nothing added to commit but untracked files present (use "git add" to track)
```

+ Now you can add, commit, and push the changes to your forked repo:

```
git add .
git commit -m "Compiled B1N_tms_FC_target and removed internal functions"
git push origin develop
```
